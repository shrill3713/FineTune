#!/usr/bin/env python3
"""Build and sign a local unnotarized preview. This script never uploads anything."""
import argparse
import hashlib
import json
import os
from pathlib import Path
import plistlib
import re
import shutil
import subprocess
import tempfile

ROOT = Path(__file__).resolve().parents[1]

def run(*args, **kwargs):
    subprocess.run([str(arg) for arg in args], check=True, **kwargs)

def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument('--identity', default=os.environ.get('SIGNING_IDENTITY'))
    parser.add_argument('--arch', choices=['arm64', 'universal'], default='universal')
    parser.add_argument('--output', type=Path, default=ROOT / 'build/preview')
    args = parser.parse_args()
    identity = args.identity
    if not identity:
        listing = subprocess.check_output(['security', 'find-identity', '-v', '-p', 'codesigning'], text=True)
        identities = re.findall(r'([A-F0-9]{40}) "Developer ID Application: [^\"]+"', listing)
        if len(identities) != 1:
            raise SystemExit('Set SIGNING_IDENTITY to the intended Developer ID Application identity.')
        identity = identities[0]
    output = args.output.resolve()
    output.mkdir(parents=True, exist_ok=True)
    derived = ROOT / 'build/DerivedData'
    run('xcodebuild', '-project', ROOT / 'FineTune.xcodeproj', '-scheme', 'FineTune',
        '-configuration', 'Release', '-derivedDataPath', derived,
        'CODE_SIGNING_ALLOWED=NO', 'ONLY_ACTIVE_ARCH=NO',
        'ARCHS=arm64 x86_64' if args.arch == 'universal' else 'ARCHS=arm64', 'build', cwd=ROOT)
    with tempfile.TemporaryDirectory(prefix='.package-', dir=output) as temporary:
        staging = Path(temporary)
        app = staging / 'FineTune Scroll.app'
        run('ditto', derived / 'Build/Products/Release/FineTune.app', app)
        # Sign Mach-O leaves before enclosing frameworks/XPC bundles and the application.
        binaries = []
        for path in app.rglob('*'):
            if path.is_file() and not path.is_symlink():
                description = subprocess.check_output(['file', '-b', str(path)], text=True)
                if 'Mach-O' in description:
                    binaries.append(path)
        for binary in sorted(binaries, key=lambda p: len(p.parts), reverse=True):
            run('codesign', '--force', '--options', 'runtime', '--timestamp', '--sign', identity, binary)
        containers = [p for p in app.rglob('*') if p.is_dir() and not p.is_symlink()
                      and p.suffix in {'.framework', '.xpc', '.app', '.bundle'}]
        for container in sorted(containers, key=lambda p: len(p.parts), reverse=True):
            run('codesign', '--force', '--options', 'runtime', '--timestamp', '--sign', identity, container)
        run('codesign', '--force', '--options', 'runtime', '--timestamp', '--sign', identity,
            '--entitlements', ROOT / 'FineTune/FineTune.entitlements', app)
        run('codesign', '--verify', '--deep', '--strict', '--verbose=2', app)
        info = plistlib.loads((app / 'Contents/Info.plist').read_bytes())
        assert info['CFBundleIdentifier'] == 'io.github.shrill3713.FineTuneScroll'
        assert info['CFBundleDisplayName'] == f'FineTune Scroll — Preview {info["CFBundleVersion"]}'
        assert 'SUFeedURL' not in info
        assert info['CFBundleURLTypes'][0]['CFBundleURLSchemes'] == ['finetune-scroll']
        locales = ['en', 'zh-Hans', 'zh-Hant', 'ja', 'ko', 'ru']
        for locale in locales[1:]:
            assert (app / f'Contents/Resources/{locale}.lproj/Localizable.strings').is_file(), locale
        (staging / 'Applications').symlink_to('/Applications')
        (staging / 'INSTALL.txt').write_text(
            'FineTune Scroll preview — Developer ID signed, not notarized by Apple.\n\n'
            'Quit the official FineTune app before launching this fork.\n'
            'Drag FineTune Scroll.app to Applications, eject the disk image, and open the app.\n'
            'If blocked by macOS, dismiss the message, open System Settings > Privacy & Security,\n'
            'choose Open Anyway for FineTune Scroll, then confirm Open. Repeat for the DMG if needed.\n'
            'Enable gestures in Settings > Shortcuts and grant Accessibility access when prompted.\n'
            'Only discrete mouse wheels are supported. Hidden bars must be revealed first.\n'
            'This local preview has not been approved for public distribution.\n')
        version = info['CFBundleShortVersionString']
        dmg = output / f'FineTune-Scroll-{version}-preview.{info["CFBundleVersion"]}-{args.arch}.dmg'
        if dmg.exists():
            dmg.unlink()
        run('hdiutil', 'create', '-volname', 'FineTune Scroll', '-srcfolder', staging,
            '-format', 'UDZO', '-ov', dmg)
        run('codesign', '--force', '--timestamp', '--sign', identity, dmg)
        run('codesign', '--verify', '--strict', '--verbose=2', dmg)
        run('hdiutil', 'verify', dmg)
        checksum = hashlib.sha256(dmg.read_bytes()).hexdigest()
        (output / 'SHA256SUMS.txt').write_text(f'{checksum}  {dmg.name}\n')
        commit = subprocess.check_output(['git', '-C', str(ROOT), 'rev-parse', 'HEAD'], text=True).strip()
        dirty = bool(subprocess.check_output(['git', '-C', str(ROOT), 'status', '--porcelain'], text=True).strip())
        manifest = dict(version=version, build=info['CFBundleVersion'], sourceCommit=commit,
                        sourceDirty=dirty, architecture=args.arch, signed=True, notarized=False,
                        publicationApproved=False, asset=dmg.name, sha256=checksum, locales=locales)
        (output / 'manifest.json').write_text(json.dumps(manifest, indent=2) + '\n')
        print(f'Local signed, unnotarized preview: {dmg}')
        print('No upload performed. Functionality confirmation is required before publication.')
    raw_app = derived / 'Build/Products/Release/FineTune.app'
    subprocess.run(['/System/Library/Frameworks/CoreServices.framework/Frameworks/LaunchServices.framework/Support/lsregister', '-u', str(raw_app)], stdout=subprocess.DEVNULL, stderr=subprocess.DEVNULL)
    shutil.rmtree(raw_app)

if __name__ == '__main__':
    main()
