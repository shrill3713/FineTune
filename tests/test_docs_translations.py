import hashlib
import json
from pathlib import Path
import subprocess
import shutil
import sys
import tempfile
import unittest

ROOT = Path(__file__).resolve().parents[1]
sys.path.insert(0, str(ROOT / 'scripts'))
from check_docs_translations import Repository, validate
from render_release_notes import render
from render_readme import render_readme
from doc_rendering import rebase_links

PHRASES = {'zh-CN': '完整的中文翻译。', 'zh-TW': '完整的繁體中文翻譯。',
           'ja': '完全な日本語の翻訳です。', 'ko': '완전한 한국어 번역입니다.', 'ru': 'Полный перевод на русский язык.'}

class DocumentationParityTests(unittest.TestCase):
    def setUp(self):
        self.temp = tempfile.TemporaryDirectory()
        self.root = Path(self.temp.name)
        (self.root / 'localization/docs').mkdir(parents=True)
        (self.root / 'docs/releases').mkdir(parents=True)
        self.source = '<!-- doc-language: en -->\n\n<!-- l10n:review-notice -->\nMachine translations await human review.\n\n<!-- l10n:feature -->\n## Volume control\n\nChange by 5 points; download `example.dmg` from [Releases](https://example.com/releases).\n'
        config = {'publishedBranch': 'finetune-scroll-preview', 'locales': PHRASES,
                  'documents': [{'id':'readme','source':'README.md',
                                 'translations':{locale:f'README.{locale}.md' for locale in PHRASES},'invariantBlocks':[]}],
                  'archivedReleases':[]}
        (self.root / 'localization/docs/config.json').write_text(json.dumps(config))
        (self.root / 'README.md').write_text(self.source)
        self.write_translations()

    def tearDown(self): self.temp.cleanup()

    def write_translations(self):
        digest = hashlib.sha256((self.root / 'README.md').read_bytes()).hexdigest()
        for locale, phrase in PHRASES.items():
            (self.root / f'README.{locale}.md').write_text(
                f'<!-- doc-language: {locale} -->\n<!-- source-sha256: {digest} -->\n\n'
                f'<!-- l10n:review-notice -->\n{phrase}\n\n<!-- l10n:feature -->\n## {phrase}\n\n'
                f'{phrase} 5 `example.dmg` [↗](https://example.com/releases).\n')

    def errors(self, revision=None): return validate(Repository(self.root, revision))

    def test_complete_fixture_passes(self): self.assertEqual(self.errors(), [])

    def test_missing_language_fails(self):
        (self.root / 'README.ja.md').unlink()
        self.assertTrue(any('README.ja.md' in e for e in self.errors()))

    def test_stale_source_fails(self):
        (self.root / 'README.md').write_text(self.source.replace('Volume control', 'Audio volume control'))
        self.assertTrue(any('stale English' in e for e in self.errors()))

    def test_untranslated_section_fails(self):
        path = self.root / 'README.ru.md'
        path.write_text(path.read_text().replace(PHRASES['ru'], 'Machine translations await human review.', 1))
        self.assertTrue(any('untranslated' in e for e in self.errors()))

    def test_altered_identifier_fails(self):
        path = self.root / 'README.ko.md'
        path.write_text(path.read_text().replace('example.dmg', 'other.dmg'))
        self.assertTrue(any('technical identifiers' in e for e in self.errors()))

    def test_empty_section_fails(self):
        path = self.root / 'README.zh-CN.md'
        path.write_text(path.read_text().replace(PHRASES['zh-CN'], '', 1))
        self.assertTrue(any('empty section' in e for e in self.errors()))

    def test_changed_link_and_number_fail(self):
        path = self.root / 'README.zh-TW.md'
        path.write_text(path.read_text().replace('example.com/releases', 'example.com/wrong').replace(' 5 ', ' 6 '))
        self.assertTrue(any('changed links' in e for e in self.errors()))
        self.assertTrue(any('changed numbers' in e for e in self.errors()))

    def test_new_release_requires_registration(self):
        (self.root / 'docs/releases/1.9.2-scroll.md').write_text('# New release\n')
        self.assertTrue(any('new release requires' in e for e in self.errors()))

    def git(self, *args):
        return subprocess.check_output(['git','-C',str(self.root),*args],stderr=subprocess.DEVNULL,text=True).strip()

    def test_committed_revision_cannot_be_masked_by_working_tree(self):
        self.git('init','-q')
        self.git('config','user.name','FineTune Scroll Contributors')
        self.git('config','user.email','47218763+shrill3713@users.noreply.github.com')
        self.git('add','.')
        self.git('commit','-qm','Complete translations')
        complete = self.git('rev-parse','HEAD')
        (self.root / 'README.md').write_text(self.source.replace('Volume control','New volume controls'))
        self.git('add','README.md');self.git('commit','-qm','English-only change')
        self.write_translations() # Uncommitted repairs must not make the push pass.
        self.assertEqual(self.errors(), [])
        self.assertTrue(any('stale English' in e for e in self.errors('HEAD')))
        self.assertEqual(self.errors(complete), [])
        # Exercise the real hook entry point with exactly the revision Git sends.
        (self.root / 'scripts').mkdir()
        shutil.copy(ROOT / 'scripts/check_docs_translations.py', self.root / 'scripts')
        shutil.copy(ROOT / 'scripts/check_email_privacy.py', self.root / 'scripts')
        hook = self.root / 'pre-push'
        shutil.copy(ROOT / '.githooks/pre-push', hook)
        def push_check(revision):
            return subprocess.run(['sh', str(hook)], cwd=self.root, text=True,
                input=f'refs/heads/preview {revision} refs/heads/finetune-scroll-preview {"0" * 40}\n',
                capture_output=True)
        rejected = push_check(self.git('rev-parse', 'HEAD'))
        self.assertNotEqual(rejected.returncode, 0)
        self.assertIn('stale English', rejected.stderr)
        self.assertEqual(push_check(complete).returncode, 0)

    def test_altered_checksum_fails(self):
        path = ROOT / 'docs/releases/ru/preview-14.md'
        text = path.read_text()
        changed = text.replace('16614602ba538ee64379668d0981a045a347f98e8a8fce25531f2182e7fa2955', '0' * 64)
        class AlteredRepository(Repository):
            def read(self, name):
                return changed if name == 'docs/releases/ru/preview-14.md' else super().read(name)
        self.assertTrue(any('invariant content changed' in e for e in validate(AlteredRepository(ROOT))))

    def test_current_release_render_is_complete_and_ordered(self):
        repo = Repository(ROOT)
        body = render(repo, '1.9.1-scroll')
        self.assertEqual(body.count('name="notes-languages"'), 6)
        self.assertEqual(body.count('name="notes-languages" open'), 1)
        self.assertTrue(body.startswith('<details lang="en" name="notes-languages" open>'))
        self.assertEqual(body.count('<details>'), 6)  # Nested build details stay collapsed.
        self.assertEqual(body.count('</details>'), 12)
        for label in ['简体中文','繁體中文','日本語','한국어','Русский']:
            self.assertIn(f'<summary>{label}</summary>', body)
        self.assertNotIn('<!-- l10n:', body)
        self.assertEqual(body.count('16614602ba538ee64379668d0981a045a347f98e8a8fce25531f2182e7fa2955'),6)
        self.assertLess(body.index('- Independent Menu bar'),body.index('- Settings → General → Language'))
        self.assertLess(body.index('- Settings → General → Language'),body.index('- Choose Restart Now'))

    def test_generated_readme_is_current_and_language_ordered(self):
        repo = Repository(ROOT)
        body = render_readme(repo)
        self.assertEqual(body, repo.read('README.md'))
        self.assertEqual(body.count('name="readme-languages"'), 6)
        self.assertEqual(body.count('name="readme-languages" open'), 1)
        labels = ['English', '简体中文', '繁體中文', '日本語', '한국어', 'Русский']
        positions = [body.index(f'<summary>{label}</summary>') for label in labels]
        self.assertEqual(positions, sorted(positions))
        self.assertLess(body.index('## Get started'), body.index('## Dock access'))
        english = body.split('</details>')[0]
        self.assertTrue(english.rstrip().endswith('upstream features and dependencies.'))
        self.assertIn('[GPL-3.0](LICENSE)', body)
        self.assertIn('(docs/upstream/README.upstream.md)', body)

    def test_stale_generated_readme_fails_validation(self):
        class StaleReadme(Repository):
            def read(self, name):
                return 'Old generated README' if name == 'README.md' else super().read(name)
        self.assertTrue(any('generated content is stale' in e for e in validate(StaleReadme(ROOT))))

    def test_readme_links_rebase_without_changing_external_or_anchor_links(self):
        source = '[License](../../LICENSE) [Guide](../usage/README.md#help) [Web](https://example.com) [Here](#help)'
        self.assertEqual(rebase_links(source, 'docs/readme/README.md'),
                         '[License](LICENSE) [Guide](docs/usage/README.md#help) [Web](https://example.com) [Here](#help)')

if __name__ == '__main__': unittest.main()
