#!/usr/bin/env python3
"""Publish validated multilingual notes, or explicitly create a release from existing assets.

Never rebuilds the app or moves tags. Creation stages and verifies a draft before
publishing; updating an existing release preserves all assets and release status.
"""
import argparse
import hashlib
import json
from pathlib import Path
import subprocess
import tempfile
from check_email_privacy import check_release_text
from check_docs_translations import Repository, ROOT
from render_release_notes import render

FIELDS = 'assets,tagName,isDraft,isPrerelease,name,body,url'
PUBLIC_REPO = 'shrill3713/FineTune'


def asset_contents(assets):
    return sorted((a['name'], a['size'], a.get('digest')) for a in assets)


def release_snapshot(release):
    return (release['body'], release['tagName'], release['isDraft'], release['isPrerelease'],
            release['name'], sorted((a['name'], a['apiUrl'], a['size'], a.get('digest')) for a in release['assets']))


def validate_assets(doc, directory, reference_assets):
    """Reject missing/altered bytes and mismatched manifests before any remote mutation."""
    directory = Path(directory)
    manifest_path = directory / 'manifest.json'
    if manifest_path.is_symlink() or not manifest_path.is_file():
        raise ValueError('Manifest must be a regular file')
    manifest = json.loads(manifest_path.read_text())
    name = manifest['asset']
    if Path(name).name != name or not name.endswith('.dmg'):
        raise ValueError('Unsafe or unsupported manifest asset name')
    expected_names = {name, 'SHA256SUMS.txt', 'manifest.json'}
    if {p.name for p in directory.iterdir()} != expected_names:
        raise ValueError('Asset directory must contain exactly the original DMG, checksum and manifest')
    paths = [directory / name for name in sorted(expected_names)]
    if any(p.is_symlink() or not p.is_file() for p in paths):
        raise ValueError('Release assets must be regular files')
    actual = [(p.name, p.stat().st_size, 'sha256:' + hashlib.sha256(p.read_bytes()).hexdigest()) for p in paths]
    if sorted(actual) != asset_contents(reference_assets):
        raise ValueError('Release assets differ from the original published bytes')
    if manifest.get('sourceCommit') != doc['binarySource'] or manifest.get('sourceDirty') is not False:
        raise ValueError('Manifest does not match the exact clean binary source')
    if manifest.get('signed') is not True or manifest.get('architecture') != 'universal' or manifest.get('notarized') is not False:
        raise ValueError('Expected the existing signed, universal, unnotarized build')
    digest = hashlib.sha256((directory / name).read_bytes()).hexdigest()
    checksums = [line.split(maxsplit=1) for line in (directory / 'SHA256SUMS.txt').read_text().splitlines() if line.strip()]
    if manifest.get('sha256') != digest or checksums != [[digest, name]]:
        raise ValueError('DMG checksum or manifest hash mismatch')
    return paths


class GitHub:
    def __init__(self, repo): self.repo = repo

    def json(self, *args):
        return json.loads(subprocess.check_output(['gh', *args]))

    def release(self, tag):
        return self.json('release', 'view', tag, '--repo', self.repo, '--json', FIELDS)

    def require_absent(self, tag):
        result = subprocess.run(['gh', 'api', f'repos/{self.repo}/releases/tags/{tag}'], capture_output=True, text=True)
        if result.returncode == 0: raise ValueError('Release already exists; refusing to replace it')
        if 'HTTP 404' not in result.stderr:
            raise ValueError('Could not confirm that the new release is absent: ' + result.stderr.strip())

    def tag_source(self, tag):
        obj = self.json('api', f'repos/{self.repo}/git/ref/tags/{tag}')['object']
        while obj['type'] == 'tag':
            obj = self.json('api', f'repos/{self.repo}/git/tags/{obj["sha"]}')['object']
        if obj['type'] != 'commit': raise ValueError('Release tag must resolve to a commit')
        return obj['sha']

    def create_draft(self, doc, notes):
        subprocess.run(['gh','release','create',doc['tag'],'--repo',self.repo,'--verify-tag',
                        '--draft','--prerelease=false','--title',doc['title'],'--notes-file',str(notes)],check=True)

    def upload(self, tag, paths):
        subprocess.run(['gh','release','upload',tag,'--repo',self.repo,*map(str,paths)],check=True)

    def publish(self, tag, latest):
        command = ['gh','release','edit',tag,'--repo',self.repo,'--draft=false','--prerelease=false']
        if latest: command.append('--latest')
        subprocess.run(command,check=True)

    def latest(self): return self.json('api', f'repos/{self.repo}/releases/latest')['tag_name']


def publish_new_release(github, doc, body, directory, latest=False):
    original = github.release(doc['assetSourceTag'])
    if original['isDraft']: raise ValueError('Asset source must be a published release')
    paths = validate_assets(doc, directory, original['assets'])
    for tag in [doc['tag'], doc['assetSourceTag']]:
        if github.tag_source(tag) != doc['binarySource']:
            raise ValueError('Release tag does not match the exact binary source: ' + tag)
    github.require_absent(doc['tag'])
    with tempfile.TemporaryDirectory(prefix='finetune-release-notes-') as temporary:
        notes = Path(temporary) / 'notes.md'; notes.write_text(body)
        github.create_draft(doc, notes)
        github.upload(doc['tag'], paths)
    draft = github.release(doc['tag'])
    if (not draft['isDraft'] or draft['isPrerelease'] or draft['name'] != doc['title']
            or draft['body'].strip() != body.strip()
            or asset_contents(draft['assets']) != asset_contents(original['assets'])):
        raise ValueError('Draft verification failed; release remains unpublished')
    if release_snapshot(github.release(doc['assetSourceTag'])) != release_snapshot(original):
        raise ValueError('Original preview release unexpectedly changed')
    github.publish(doc['tag'], latest)
    after = github.release(doc['tag'])
    if after['isDraft'] or after['isPrerelease'] or after['body'].strip() != body.strip():
        raise ValueError('Published stable release verification failed')
    if asset_contents(after['assets']) != asset_contents(original['assets']):
        raise ValueError('Published assets differ from the original bytes')
    if latest and github.latest() != doc['tag']: raise ValueError('Latest release verification failed')
    if release_snapshot(github.release(doc['assetSourceTag'])) != release_snapshot(original):
        raise ValueError('Original preview release unexpectedly changed')
    return after['url']


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument('--release', required=True)
    parser.add_argument('--repo', default=PUBLIC_REPO)
    parser.add_argument('--dry-run', action='store_true')
    parser.add_argument('--create-release', action='store_true', help='Create a verified draft from an existing release’s unchanged assets, then publish it')
    parser.add_argument('--assets-dir', type=Path)
    parser.add_argument('--latest', action='store_true')
    args = parser.parse_args()
    if args.create_release != bool(args.assets_dir): parser.error('--create-release and --assets-dir must be used together')
    if args.latest and not args.create_release: parser.error('--latest requires explicit release creation')
    if subprocess.check_output(['git','-C',str(ROOT),'status','--porcelain'],text=True).strip():
        raise SystemExit('Commit English and all five translations before publishing.')
    repo = Repository(revision='HEAD')
    body = render(repo, args.release)
    config = json.loads(repo.read('localization/docs/config.json'))
    doc = next(d for d in config['documents'] if d['id'] == args.release and 'tag' in d)
    try:
        check_release_text(body, doc.get('title', ''), doc['tag'],
                           required=not args.dry_run and args.repo.lower() == PUBLIC_REPO.lower())
    except ValueError as error:
        raise SystemExit(str(error)) from None
    subprocess.run(['python3', str(ROOT / 'scripts/check_localizations.py')],check=True)
    if args.dry_run: print(body); return
    github = GitHub(args.repo)
    remote = github.json('api', f'repos/{args.repo}/branches/{config["publishedBranch"]}')
    if remote['commit']['sha'] != repo.revision:
        raise SystemExit('Push the complete validated documentation commit before updating the release.')
    if args.create_release:
        url = publish_new_release(github, doc, body, args.assets_dir, args.latest)
    else:
        before = github.release(doc['tag'])
        if before['isDraft']: raise SystemExit('Default mode updates an existing published release only.')
        with tempfile.TemporaryDirectory(prefix='finetune-release-notes-') as temporary:
            path = Path(temporary) / 'notes.md'; path.write_text(body)
            subprocess.run(['gh','release','edit',doc['tag'],'--repo',args.repo,'--notes-file',str(path)],check=True)
        after = github.release(doc['tag'])
        assert before['tagName'] == after['tagName'] and asset_contents(before['assets']) == asset_contents(after['assets'])
        assert sorted(a['apiUrl'] for a in before['assets']) == sorted(a['apiUrl'] for a in after['assets'])
        assert (before['isDraft'],before['isPrerelease']) == (after['isDraft'],after['isPrerelease'])
        assert after['body'].strip() == body.strip(), 'Published body mismatch'
        url = after['url']
    print('Published all six release-note languages together:', url)

if __name__ == '__main__': main()
