#!/usr/bin/env python3
"""Check macOS build products for local build paths and certificate identities."""

import argparse
import os
from pathlib import Path
import plistlib
import re
import subprocess
import tempfile

IDENTITY_KEYS = {
    "application-identifier", "com.apple.application-identifier",
    "com.apple.developer.team-identifier", "keychain-access-groups",
}
MACH_O = {bytes.fromhex(value) for value in (
    "feedface", "cefaedfe", "feedfacf", "cffaedfe", "cafebabe", "bebafeca", "cafebabf", "bfbafeca",
)}
CHUNK_SIZE = 1024 * 1024


def check_payload(path, build_paths=()):
    roots = ("/Users/", "/home/", "/var/root/", "/var/folders/",
             str(Path.home()), *map(str, build_paths))
    tokens = (*roots, "Developer ID Application:", "Apple Development:", "Apple Distribution:", "shrill3713")
    markers = tuple(token.lower().encode(encoding) for token in tokens if len(token) > 1
                    for encoding in ("utf-8", "utf-16-le", "utf-16-be"))
    overlap = max(map(len, markers)) - 1

    def inspect(label, data):
        data = data.lower()
        if any(marker in data for marker in markers):
            raise ValueError(f"Developer identity or local build path in {label}")

    def scan(file, label):
        if file.is_symlink():
            inspect(label, os.readlink(file).encode())
            return
        with file.open("rb") as stream:
            tail = b""
            while block := stream.read(CHUNK_SIZE):
                data = tail + block
                inspect(label, data)
                tail = data[-overlap:]

    if path.is_dir():
        for file in path.rglob("*"):
            relative = file.relative_to(path)
            inspect("payload filename", os.fsencode(relative))
            if file.name.lower().endswith((".provisionprofile", ".mobileprovision")):
                raise ValueError(f"Provisioning profile in {relative}")
            if file.is_symlink() or file.is_file():
                scan(file, relative)
    else:
        scan(path, path.name)


def _codesign(*arguments):
    return subprocess.run(("codesign", *map(str, arguments)), check=True, capture_output=True)


def check_signature(path, architecture=None):
    arguments = ("--arch", architecture) if architecture else ()
    details = _codesign("-dvv", *arguments, path).stderr.decode()
    lines = details.splitlines()
    if ("Signature=adhoc" not in lines or "TeamIdentifier=not set" not in lines
            or any(line.startswith("Authority=") for line in lines)):
        raise ValueError(f"Expected an ad hoc signature without an Apple team on {path.name}")
    if path.suffix.lower() == ".dmg":
        return
    entitlements = _codesign("-d", "--entitlements", "-", "--xml", *arguments, path).stdout
    if entitlements and IDENTITY_KEYS.intersection(plistlib.loads(entitlements)):
        raise ValueError(f"Developer account entitlements on {path.name}")


def is_macho(path):
    with path.open("rb") as stream:
        magic = stream.read(4)
    if magic not in MACH_O:
        return False
    # A Java class and a fat Mach-O can share the same magic.
    return b"Mach-O" in subprocess.check_output(("file", "-b", path))


def check_app(app, build_paths=()):
    subprocess.run(("codesign", "--verify", "--deep", "--strict", "--all-architectures", app), check=True)
    check_payload(app, build_paths)
    for file in app.rglob("*"):
        if file.is_symlink() or not file.is_file() or not is_macho(file):
            continue
        architectures = subprocess.check_output(("lipo", "-archs", file), text=True).split()
        for architecture in architectures:
            check_signature(file, architecture)


def check_dmg_payload(image, build_paths=()):
    check_payload(image, build_paths)
    with tempfile.TemporaryDirectory(prefix="macos-privacy-") as directory:
        expanded = Path(directory) / "expanded.cdr"
        subprocess.run(("hdiutil", "convert", "-quiet", image, "-format", "UDTO", "-o", expanded), check=True)
        check_payload(expanded, build_paths)


def check_dmg(image, build_paths=()):
    subprocess.run(("codesign", "--verify", "--strict", image), check=True)
    check_signature(image)
    subprocess.run(("hdiutil", "verify", "-quiet", image), check=True)
    check_dmg_payload(image, build_paths)
    with tempfile.TemporaryDirectory(prefix="macos-privacy-") as directory:
        mount = Path(directory) / "mount"
        mount.mkdir()
        subprocess.run(("hdiutil", "attach", "-quiet", "-readonly", "-nobrowse", "-noautoopen",
                        "-mountpoint", mount, image), check=True)
        try:
            check_payload(mount, build_paths)
            apps = list(mount.glob("*.app"))
            if not apps:
                raise ValueError("No app in the DMG")
            for app in apps:
                check_app(app, build_paths)
        finally:
            subprocess.run(("hdiutil", "detach", "-quiet", mount), check=True)


def prepare_xcode_executable(executable, package_runpath, strip_debug=False):
    commands = subprocess.check_output(("otool", "-l", executable), text=True)
    has_runpath = re.search(r"^\s*path " + re.escape(package_runpath) + r" \(offset ", commands, re.MULTILINE)
    if not has_runpath and not strip_debug:
        return

    signature = subprocess.run(("codesign", "-d", executable), capture_output=True)
    if signature.returncode == 0:
        for architecture in subprocess.check_output(("lipo", "-archs", executable), text=True).split():
            check_signature(executable, architecture)
        subprocess.run(("codesign", "--remove-signature", executable), check=True)
    elif b"not signed at all" not in signature.stderr:
        signature.check_returncode()

    if has_runpath:
        subprocess.run(("install_name_tool", "-delete_rpath", package_runpath, executable), check=True)
    if strip_debug:
        subprocess.run(("strip", "-S", executable), check=True)


def check_xcode_payload(app, build_paths, package_runpath):
    if package_runpath:
        info = plistlib.loads((app / "Contents/Info.plist").read_bytes())
        prepare_xcode_executable(app / "Contents/MacOS" / info["CFBundleExecutable"], package_runpath)
        # Xcode's copied Swift package products may contain debug symbol paths and a
        # build-only runpath. Keep the unmodified binaries in the build directory.
        for framework in (app / "Contents/Frameworks").glob("*_PackageProduct.framework"):
            executable = (framework / framework.stem).resolve(strict=True)
            if framework.is_symlink() or not executable.is_relative_to(framework.resolve()):
                raise ValueError(f"Package executable is outside {framework.name}")
            prepare_xcode_executable(executable, package_runpath, strip_debug=True)
            subprocess.run(("codesign", "--force", "--sign", "-", "--timestamp=none", framework), check=True)
    check_payload(app, build_paths)


if __name__ == "__main__":
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("artifact", type=Path)
    parser.add_argument("--build-path", type=Path, action="append", default=[])
    parser.add_argument("--xcode-payload", action="store_true", help="Check the app before Xcode signs it")
    parser.add_argument("--remove-package-runpath", help="Remove Xcode's exact build-only package search path")
    args = parser.parse_args()
    if args.xcode_payload:
        check_xcode_payload(args.artifact, args.build_path, args.remove_package_runpath)
    elif args.artifact.suffix.lower() == ".dmg":
        check_dmg(args.artifact, args.build_path)
    elif args.artifact.suffix.lower() == ".app":
        check_app(args.artifact, args.build_path)
    else:
        check_payload(args.artifact, args.build_path)
        check_signature(args.artifact)
