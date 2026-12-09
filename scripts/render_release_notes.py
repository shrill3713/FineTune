#!/usr/bin/env python3
"""Render a complete multilingual release body only after documentation validation."""
import argparse
import json
from pathlib import Path
import re
from check_docs_translations import Repository, check


def render(repo, release):
    check(repo)
    config = json.loads(repo.read('localization/docs/config.json'))
    doc = next(d for d in config['documents'] if d['id'] == release and 'tag' in d)
    def clean(path):
        return re.sub(r'^<!-- (?:l10n:.*|doc-language:.*|source-sha256:.*) -->\n?', '', repo.read(path), flags=re.M).strip()
    body = clean(doc['source'])
    for locale, label in config['locales'].items():
        body += f'\n\n<details>\n<summary>{label}</summary>\n\n{clean(doc["translations"][locale])}\n\n</details>'
    return body + '\n'


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument('--release', required=True)
    parser.add_argument('--revision')
    parser.add_argument('--output', type=Path, required=True)
    args = parser.parse_args()
    args.output.write_text(render(Repository(revision=args.revision), args.release))
    print('Validated multilingual release body:', args.output)

if __name__ == '__main__': main()
