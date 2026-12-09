#!/usr/bin/env python3
"""Record a locale's reviewed English source after its translation has been updated.

This acknowledges source synchronization only; it does not certify native-speaker review.
"""
import argparse
import hashlib
import json
import re
from check_docs_translations import ROOT, NATIVE


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument('--document', required=True)
    parser.add_argument('--locale', choices=list(NATIVE), required=True)
    parser.add_argument('--translation-updated', action='store_true', required=True,
                        help='Acknowledge that the complete translation has been updated/reviewed')
    args = parser.parse_args()
    config = json.loads((ROOT / 'localization/docs/config.json').read_text())
    doc = next(d for d in config['documents'] if d['id'] == args.document)
    digest = hashlib.sha256((ROOT / doc['source']).read_bytes()).hexdigest()
    path = ROOT / doc['translations'][args.locale]
    content = path.read_text()
    if not re.search(r'^<!-- source-sha256: [a-f0-9]{64} -->$',content,re.M):
        raise SystemExit('Expected one existing source fingerprint; use the current document format.')
    content = re.sub(r'^<!-- source-sha256: [a-f0-9]{64} -->$',f'<!-- source-sha256: {digest} -->',content,flags=re.M)
    path.write_text(content)
    print('Recorded translated source revision:',path.relative_to(ROOT))

if __name__ == '__main__': main()
