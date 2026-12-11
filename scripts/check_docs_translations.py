#!/usr/bin/env python3
"""Check complete documentation translations in a working tree or committed revision.

Source fingerprints record review freshness, not linguistic correctness. Native-speaker
review remains necessary. Archived upstream/internal documents are deliberately excluded.
"""
import argparse
from collections import Counter
import hashlib
import json
import posixpath
from pathlib import Path, PurePosixPath
import re
import subprocess
import sys

ROOT = Path(__file__).resolve().parents[1]
CONFIG = 'localization/docs/config.json'
MARKER = re.compile(r'^<!-- l10n:([a-zA-Z0-9_-]+) -->\s*$', re.M)
FENCES = re.compile(r'^```[^\n]*\n.*?^```[ \t]*$', re.M | re.S)
INLINE = re.compile(r'(?<!`)`([^`\n]+)`(?!`)')
LINKS = re.compile(r'!?\[[^\]]*\]\(([^\s)]+)(?:\s+"[^"]*")?\)')
HTML_LINKS = re.compile(r'(?:href|src)=["\']([^"\']+)["\']')
INVARIANTS = ('FineTune Scroll', 'FineTune', 'macOS', 'AutoEQ', 'DDC', 'HDMI', 'DMG',
              'GitHub', 'GPL-3.0', 'Developer ID', 'Intel', 'Apple Silicon')
NATIVE = {'zh-CN': r'[\u3400-\u9fff]', 'zh-TW': r'[\u3400-\u9fff]',
          'ja': r'[\u3040-\u30ff\u3400-\u9fff]', 'ko': r'[\uac00-\ud7af]', 'ru': r'[\u0400-\u04ff]'}

class Repository:
    def __init__(self, root=ROOT, revision=None):
        self.root = Path(root)
        self.revision = None
        if revision:
            self.revision = subprocess.check_output(
                ['git', '-C', str(self.root), 'rev-parse', '--verify', '--end-of-options', revision + '^{commit}'], text=True).strip()
            self.paths = set(subprocess.check_output(
                ['git', '-C', str(self.root), 'ls-tree', '-r', '--name-only', self.revision], text=True).splitlines())
        else:
            self.paths = None

    def read(self, path):
        p = PurePosixPath(path)
        if p.is_absolute() or '..' in p.parts:
            raise ValueError('Unsafe documentation path: ' + path)
        if self.revision:
            if path not in self.paths: raise FileNotFoundError(path)
            return subprocess.check_output(['git', '-C', str(self.root), 'show', self.revision + ':' + path]).decode()
        return (self.root / path).read_text()

    def exists(self, path):
        return path in self.paths if self.revision else (self.root / path).is_file()

    def release_sources(self):
        if self.revision:
            return {p for p in self.paths if re.fullmatch(r'docs/releases/[^/]+\.md', p)}
        return {str(p.relative_to(self.root)) for p in (self.root / 'docs/releases').glob('*.md')}


def parse(text):
    markers = list(MARKER.finditer(text))
    if not markers: raise ValueError('missing translation section markers')
    preamble = text[:markers[0].start()]
    if re.sub(r'<!--.*?-->', '', preamble, flags=re.S).strip():
        raise ValueError('untracked content before first section')
    blocks = {}
    for i, marker in enumerate(markers):
        key = marker.group(1)
        if key in blocks: raise ValueError('duplicate section ' + key)
        body = text[marker.end():markers[i+1].start() if i+1 < len(markers) else len(text)].strip()
        if not body: raise ValueError('empty section ' + key)
        blocks[key] = body
    return blocks


def technical(text):
    fences = FENCES.findall(text)
    plain = FENCES.sub('', text)
    code = INLINE.findall(plain)
    links = LINKS.findall(plain) + HTML_LINKS.findall(plain)
    prose = INLINE.sub('', plain)
    prose = LINKS.sub('', prose)
    numbers = [x.replace(',', '.') for x in re.findall(r'\d+(?:[.,/]\d+)*', prose)]
    return Counter(fences), Counter(code), Counter(links), Counter(numbers)


def validate(repo, check_generated=True):
    errors = []
    try: config = json.loads(repo.read(CONFIG))
    except (FileNotFoundError, ValueError) as error: return [str(error)]
    if set(config['locales']) != set(NATIVE): errors.append('Configuration must contain all five required locales')
    registered = {d['source'] for d in config['documents']}
    archived = {f'docs/releases/{r}.md' for r in config.get('archivedReleases', [])}
    for source in repo.release_sources() - registered - archived:
        errors.append(source + ': new release requires all five translations and registration')
    for doc in config['documents']:
        source = doc['source']
        try:
            english = repo.read(source)
            original = parse(english)
        except (FileNotFoundError, ValueError) as error:
            errors.append(f'{source}: {error}'); continue
        if '<!-- doc-language: en -->' not in english: errors.append(source + ': wrong source language')
        digest = hashlib.sha256(english.encode()).hexdigest()
        first_changes = [k for k in original if k.startswith('change-')][:len(doc.get('firstChanges', []))]
        if first_changes != doc.get('firstChanges', []): errors.append(source + ': required release feature order changed')
        if 'review-notice' not in original: errors.append(source + ': human-review notice missing')
        if set(doc['translations']) != set(NATIVE): errors.append(source + ': missing locale registration')
        for locale in NATIVE:
            path = doc['translations'].get(locale)
            if not path: continue
            try:
                content = repo.read(path)
                translated = parse(content)
            except (FileNotFoundError, ValueError) as error:
                errors.append(f'{path}: {error}'); continue
            if f'<!-- doc-language: {locale} -->' not in content: errors.append(path + ': wrong document language')
            if f'<!-- source-sha256: {digest} -->' not in content: errors.append(path + ': stale English source fingerprint')
            if list(translated) != list(original): errors.append(path + ': missing, extra, or reordered sections')
            for key, text in original.items():
                if key not in translated: continue
                target = translated[key]
                where = f'{path} [{key}]'
                if key in doc.get('invariantBlocks', []):
                    if text != target: errors.append(where + ': invariant content changed')
                    continue
                if text == target or not re.search(NATIVE[locale], target):
                    errors.append(where + ': untranslated section')
                for line in text.splitlines():
                    if len(line) > 45 and len(re.findall('[A-Za-z]+', line)) > 7 and line in target:
                        errors.append(where + ': untranslated English line')
                expected = technical(text); actual = technical(target)
                for name, left, right in zip(('code blocks', 'technical identifiers', 'links', 'numbers'), expected, actual):
                    if left != right: errors.append(where + ': changed ' + name)
                for word in INVARIANTS:
                    if text.count(word) != target.count(word): errors.append(where + ': changed product/technical name ' + word)
                for pattern, name in [(r'^#{1,6} ', 'headings'), (r'^\s*(?:- |\d+\. )', 'list items')]:
                    if len(re.findall(pattern, text, re.M)) != len(re.findall(pattern, target, re.M)):
                        errors.append(where + ': incomplete ' + name)
            for link in LINKS.findall(content) + HTML_LINKS.findall(content):
                if '://' in link or link.startswith('#') or link.startswith('mailto:'): continue
                clean = link.split('#')[0]
                local = posixpath.normpath(str(PurePosixPath(path).parent / clean))
                if not repo.exists(local): errors.append(path + ': missing local link ' + link)
        for link in LINKS.findall(english) + HTML_LINKS.findall(english):
            if '://' in link or link.startswith(('#', 'mailto:')): continue
            local = posixpath.normpath(str(PurePosixPath(source).parent / link.split('#')[0]))
            if not repo.exists(local): errors.append(source + ': missing local link ' + link)
    readme = next((d for d in config['documents'] if d['id'] == 'readme'), None)
    if check_generated and readme and readme['source'] != 'README.md':
        from render_readme import render_readme
        try:
            if repo.read('README.md') != render_readme(repo):
                errors.append('README.md: generated content is stale; run python3 scripts/render_readme.py')
        except (FileNotFoundError, ValueError) as error:
            errors.append('README.md: ' + str(error))
    return sorted(set(errors))


def check(repo, check_generated=True):
    errors = validate(repo, check_generated=check_generated)
    if errors: raise ValueError('\n'.join(errors))


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument('--revision', help='Check files from this commit, ignoring working-tree changes')
    parser.add_argument('--pre-push', action='store_true')
    args = parser.parse_args()
    try:
        if args.pre_push:
            published = json.loads(Repository().read(CONFIG))['publishedBranch']
            for line in sys.stdin:
                _, sha, remote_ref, _ = line.split()
                if set(sha) == {'0'} or not remote_ref.startswith('refs/heads/'): continue
                repo = Repository(revision=sha)
                if repo.exists(CONFIG) or remote_ref == 'refs/heads/' + published: check(repo)
        else: check(Repository(revision=args.revision))
    except (ValueError, FileNotFoundError, subprocess.CalledProcessError) as error:
        print('Documentation translation check failed:\n' + str(error), file=sys.stderr)
        return 1
    print('Verified complete, current documentation in English and all five translations.')
    return 0

if __name__ == '__main__': sys.exit(main())
