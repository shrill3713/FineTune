#!/usr/bin/env python3
"""Regenerate Xcode string catalogs from the reviewed six-column translation table."""
import json
from pathlib import Path
import plistlib

ROOT = Path(__file__).resolve().parents[1]
LOCALES = ('zh-Hans', 'zh-Hant', 'ja', 'ko', 'ru')

def entry(values):
    return {'localizations': {locale: {'stringUnit': {'state': 'translated', 'value': value}}
                              for locale, value in zip(LOCALES, values)}}

def main():
    rows = {}
    for line in (ROOT / 'localization/translations.txt').read_text().splitlines():
        if not line or line.startswith('#'):
            continue
        key, *values = line.split('|')
        assert len(values) == 5, line
        assert key not in rows, f'Duplicate key: {key}'
        rows[key] = values
    catalog = {'sourceLanguage': 'en', 'strings': {key: entry(values) for key, values in sorted(rows.items())}, 'version': '1.0'}
    (ROOT / 'FineTune/Localizable.xcstrings').write_text(json.dumps(catalog, ensure_ascii=False, indent=2) + '\n')
    info = plistlib.loads((ROOT / 'FineTune/Info.plist').read_bytes())
    prompts = {}
    for key in ('NSAudioCaptureUsageDescription', 'NSMicrophoneUsageDescription', 'NSBluetoothAlwaysUsageDescription'):
        english = info[key]
        prompts[key] = entry(rows[english])
        prompts[key]['localizations']['en'] = {'stringUnit': {'state': 'translated', 'value': english}}
    (ROOT / 'FineTune/InfoPlist.xcstrings').write_text(json.dumps(dict(sourceLanguage='en', strings=prompts, version='1.0'), ensure_ascii=False, indent=2) + '\n')
    print(f'Synchronized {len(rows)} translated keys and three OS permission prompts.')

if __name__ == '__main__':
    main()
