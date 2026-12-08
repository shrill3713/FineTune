#!/usr/bin/env python3
"""Validate all app locales and optionally audit compiler-extracted UI keys."""
import argparse
import json
from pathlib import Path
import re

ROOT = Path(__file__).resolve().parents[1]
LOCALES = ('zh-Hans', 'zh-Hant', 'ja', 'ko', 'ru')
FORMAT = re.compile(r'%(?:(\d+)\$)?([-+ #0]*\d*(?:\.\d+)?(?:ll|l|h|z)?[@diufoxXgGeEcs])')

def arguments(text):
    # Literal percent escapes don't take arguments. Explicit positions permit reordering.
    result = []
    for index, match in enumerate(FORMAT.finditer(text.replace('%%', '')), 1):
        position, spec = match.groups()
        result.append((int(position or index), re.sub(r'^[-+ #0\d.]+', '', spec)))
    return sorted(result)

def main():
    parser = argparse.ArgumentParser()
    parser.add_argument('--stringsdata', type=Path)
    args = parser.parse_args()
    errors = []
    catalog = json.loads((ROOT / 'FineTune/Localizable.xcstrings').read_text())
    for path in (ROOT / 'FineTune').glob('*.xcstrings'):
        data = json.loads(path.read_text())
        for key, entry in data['strings'].items():
            reference = entry.get('localizations', {}).get('en', {}).get('stringUnit', {}).get('value', key)
            for locale in LOCALES:
                unit = entry.get('localizations', {}).get(locale, {}).get('stringUnit', {})
                value = unit.get('value', '')
                if not value or unit.get('state') != 'translated':
                    errors.append(f'{path.name}: {locale}: missing {key}')
                elif arguments(value) != arguments(reference):
                    errors.append(f'{locale}: placeholder mismatch for {key!r}: {value!r}')
    if args.stringsdata:
        invariant = {'FineTune Scroll', 'FineTune', '© %@ Ronit Singh', 'GPL-3.0', 'EQ', 'Hz', '·', '⌘Q', '%', '%lld', '%lld%%'}
        for path in args.stringsdata.rglob('*.stringsdata'):
            data = json.loads(path.read_text())
            source = Path(data.get('source', ''))
            if not source.is_file() or 'FineTune' not in source.parts or 'Previews' in source.parts:
                continue
            lines = source.read_text().splitlines()
            preview = next((i + 1 for i, line in enumerate(lines) if line.lstrip().startswith('#Preview')), len(lines) + 1)
            for item in data.get('tables', {}).get('Localizable', []):
                key = item['key']
                if not key or key in invariant or re.fullmatch(r'[0-9]+[%x]?', key):
                    continue
                if item.get('location', {}).get('startingLine', 0) >= preview:
                    continue
                if key not in catalog['strings']:
                    errors.append(f'{source.name}: untranslated UI key {key!r}')
    if errors:
        raise SystemExit('\n'.join(sorted(set(errors))))
    print(f"Verified {len(catalog['strings'])} keys in all five locales, including format arguments.")

if __name__ == '__main__':
    main()
