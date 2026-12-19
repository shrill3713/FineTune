#!/usr/bin/env python3
"""Replace the local installed preview, clean duplicate copies, and optionally launch it.

No upload, permission reset, or change to official FineTune is performed.
"""
import argparse
import hashlib
import json
from pathlib import Path
import plistlib
import shutil
import subprocess
import tempfile
import uuid

ROOT = Path(__file__).resolve().parents[1]
DESTINATION = Path('/Applications/FineTune Scroll.app')
RELEASE_ID = 'com.finetuneapp.FineTuneScroll'
LEGACY_RELEASE_ID = 'io.github.shrill3713.FineTuneScroll'
FORK_IDS = {RELEASE_ID, LEGACY_RELEASE_ID, f'{RELEASE_ID}.Development', f'{LEGACY_RELEASE_ID}.Development'}
LSREGISTER = '/System/Library/Frameworks/CoreServices.framework/Frameworks/LaunchServices.framework/Support/lsregister'


def info(app):
    return plistlib.loads((app / 'Contents/Info.plist').read_bytes())


def unregister(app):
    subprocess.run([LSREGISTER, '-u', str(app)], stdout=subprocess.DEVNULL, stderr=subprocess.DEVNULL)


def trash(path):
    """Keep replaced builds recoverable; never put them back in app search results."""
    destination = Path.home() / '.Trash' / f'{path.stem}-{uuid.uuid4().hex[:8]}{path.suffix}'
    destination.parent.mkdir(exist_ok=True)
    shutil.move(str(path), destination)
    return destination



def archive_app_backup(app):
    """Archived backups remain recoverable without appearing as grantable apps."""
    allowed = FORK_IDS | {'com.finetuneapp.FineTuneUITests.xctrunner'}
    if app.suffix != '.app' or info(app).get('CFBundleIdentifier') not in allowed:
        raise ValueError('Refusing to archive an unrelated application')
    archive = app.with_suffix('.app.zip')
    if archive.exists():
        raise FileExistsError(archive)
    unregister(app)
    subprocess.run(['ditto', '-c', '-k', '--sequesterRsrc', '--keepParent', str(app), str(archive)], check=True)
    subprocess.run(['unzip', '-tq', str(archive)], check=True, stdout=subprocess.DEVNULL)
    shutil.rmtree(app)
    return archive


def remove_duplicate_apps():
    roots = [Path('/Applications'), Path.home() / 'Applications',
             ROOT / 'build/preview/staging',
             ROOT / 'build/DerivedData/Build/Products/Release',
             ROOT / 'build/DerivedData/Build/Products/Debug',
             Path('/tmp/finetune-scroll-baseline/Build/Products/Debug')]
    removed = []
    for root in roots:
        for app in root.glob('*.app'):
            if app == DESTINATION or app.is_symlink():
                continue
            try:
                identifier = info(app).get('CFBundleIdentifier')
            except (OSError, ValueError, plistlib.InvalidFileException):
                continue
            if identifier not in FORK_IDS:
                continue
            unregister(app)
            archive_app_backup(trash(app))
            removed.append(str(app))
    # Remove the generated UI test runner, not an installed or official application.
    runner = Path('/tmp/finetune-scroll-baseline/Build/Products/Debug/FineTuneUITests-Runner.app')
    if runner.is_dir() and info(runner).get('CFBundleIdentifier') == 'com.finetuneapp.FineTuneUITests.xctrunner':
        unregister(runner)
        archive_app_backup(trash(runner))
        removed.append(str(runner))
    return removed


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument('--launch', action='store_true')
    args = parser.parse_args()
    if subprocess.run(['pgrep', '-x', 'FineTune'], stdout=subprocess.DEVNULL).returncode == 0:
        raise SystemExit('Quit FineTune and FineTune Scroll before replacing the installed preview.')
    output = ROOT / 'build/preview'
    manifest = json.loads((output / 'manifest.json').read_text())
    dmg = output / manifest['asset']
    assert dmg.parent == output and dmg.name.startswith('FineTune-Scroll-')
    assert hashlib.sha256(dmg.read_bytes()).hexdigest() == manifest['sha256'], 'DMG checksum mismatch'
    subprocess.run(['codesign', '--verify', '--strict', str(dmg)], check=True)
    mounted = plistlib.loads(subprocess.check_output(['hdiutil', 'attach', '-readonly', '-nobrowse', '-plist', str(dmg)]))
    mount = next(Path(e['mount-point']) for e in mounted['system-entities'] if 'mount-point' in e)
    backup = None
    try:
        source = mount / 'FineTune Scroll.app'
        metadata = info(source)
        assert metadata['CFBundleIdentifier'] == RELEASE_ID
        assert metadata['CFBundleVersion'] == manifest['build']
        assert metadata['CFBundleDisplayName'] == f'FineTune Scroll — Preview {manifest["build"]}'
        subprocess.run(['codesign', '--verify', '--deep', '--strict', str(source)], check=True)
        with tempfile.TemporaryDirectory(prefix='.FineTuneScroll-install-', dir='/Applications') as temporary:
            incoming = Path(temporary) / 'FineTune Scroll.app'
            subprocess.run(['ditto', str(source), str(incoming)], check=True)
            subprocess.run(['codesign', '--verify', '--deep', '--strict', str(incoming)], check=True)
            if DESTINATION.exists():
                assert info(DESTINATION).get('CFBundleIdentifier') in {RELEASE_ID, LEGACY_RELEASE_ID}, 'Unexpected installed app; refusing to replace it'
                unregister(DESTINATION)
                backup = trash(DESTINATION)
            try:
                incoming.rename(DESTINATION)
            except Exception:
                if backup is not None and not DESTINATION.exists():
                    shutil.move(str(backup), DESTINATION)
                raise
    finally:
        subprocess.run(['hdiutil', 'detach', str(mount)], check=True, stdout=subprocess.DEVNULL)
    if backup is not None and backup.exists():
        archive_app_backup(backup)
    removed = remove_duplicate_apps()
    for old in output.glob('FineTune-Scroll-*-preview.*.dmg'):
        if old != dmg:
            trash(old)
            removed.append(str(old))
    subprocess.run([LSREGISTER, '-f', str(DESTINATION)], check=True)
    # Record only an installed identity and cleanup paths, never account or credential data.
    report = dict(installedPath=str(DESTINATION), displayName=metadata['CFBundleDisplayName'],
                  version=metadata['CFBundleShortVersionString'], build=metadata['CFBundleVersion'],
                  removedCopies=removed, officialFineTuneChanged=False)
    (output / 'installed.json').write_text(json.dumps(report, indent=2) + '\n')
    print(f'Installed {metadata["CFBundleDisplayName"]}, version {metadata["CFBundleShortVersionString"]}')
    print(f'Kept one installed preview; removed {len(removed)} duplicate app/installer copies to Trash.')
    if args.launch:
        subprocess.run(['open', str(DESTINATION)], check=True)


if __name__ == '__main__':
    main()
