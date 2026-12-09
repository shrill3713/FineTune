#!/usr/bin/env python3
"""Update an existing fork release body atomically after committed translation checks.

Does not upload assets, move tags, create releases, or rebuild the app.
"""
import argparse
import json
from pathlib import Path
import subprocess
import tempfile
from check_docs_translations import Repository, ROOT
from render_release_notes import render


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument('--release', required=True)
    parser.add_argument('--repo', default='shrill3713/FineTune')
    parser.add_argument('--dry-run', action='store_true')
    args = parser.parse_args()
    if subprocess.check_output(['git', '-C', str(ROOT), 'status', '--porcelain'], text=True).strip():
        raise SystemExit('Commit English and all five translations before publishing.')
    repo = Repository(revision='HEAD')
    body = render(repo, args.release)
    config = json.loads(repo.read('localization/docs/config.json'))
    doc = next(d for d in config['documents'] if d['id'] == args.release and 'tag' in d)
    subprocess.run(['python3', str(ROOT / 'scripts/check_localizations.py')], check=True)
    if args.dry_run:
        print(body); return
    branch = config['publishedBranch']
    remote = json.loads(subprocess.check_output(['gh', 'api', f'repos/{args.repo}/branches/{branch}']))
    if remote['commit']['sha'] != repo.revision:
        raise SystemExit('Push the complete validated documentation commit before updating the release.')
    before = json.loads(subprocess.check_output(['gh','release','view',doc['tag'],'--repo',args.repo,'--json','assets,tagName,isDraft']))
    if before['isDraft']: raise SystemExit('This command updates an existing published release only.')
    with tempfile.TemporaryDirectory(prefix='finetune-release-notes-') as temporary:
        path = Path(temporary) / 'notes.md'; path.write_text(body)
        subprocess.run(['gh','release','edit',doc['tag'],'--repo',args.repo,'--notes-file',str(path)],check=True)
    after = json.loads(subprocess.check_output(['gh','release','view',doc['tag'],'--repo',args.repo,'--json','assets,tagName,body,url']))
    def identities(assets):
        return sorted((a['name'], a['apiUrl'], a['size'], a.get('digest', '')) for a in assets)
    assert before['tagName'] == after['tagName'] and identities(before['assets']) == identities(after['assets']), 'Release assets unexpectedly changed'
    assert after['body'].strip() == body.strip(), 'Published body mismatch'
    print('Published all six release-note languages together:', after['url'])

if __name__ == '__main__': main()
