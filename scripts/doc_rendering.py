"""Shared GitHub language sections and source-relative link rendering."""
import posixpath
import re

LANGS = {'en': 'en', 'zh-CN': 'zh-Hans', 'zh-TW': 'zh-Hant', 'ja': 'ja', 'ko': 'ko', 'ru': 'ru'}


def clean(text):
    return re.sub(r'^<!-- (?:l10n:.*|doc-language:.*|source-sha256:.*) -->\n?', '', text, flags=re.M).strip()


def language_section(locale, label, body, group):
    opened = ' open' if locale == 'en' else ''
    return f'<details lang="{LANGS[locale]}" name="{group}"{opened}>\n<summary>{label}</summary>\n\n{body}\n\n</details>'


def rebase_links(text, source, destination='README.md'):
    def replace(match):
        url = match[2]
        if '://' in url or url.startswith(('#', 'mailto:')):
            return match[0]
        path, separator, fragment = url.partition('#')
        target = posixpath.normpath(posixpath.join(posixpath.dirname(source), path))
        relative = posixpath.relpath(target, posixpath.dirname(destination) or '.')
        return match[1] + relative + (separator + fragment if separator else '') + match[3]
    text = re.sub(r'(!?\[[^\]]*\]\()([^\s)]+)(\))', replace, text)
    return re.sub(r'((?:href|src)=["\'])([^"\']+)(["\'])', replace, text)
