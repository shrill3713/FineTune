#!/usr/bin/env python3
"""Install this checkout's documentation pre-push check without changing global Git settings."""
from pathlib import Path
import subprocess

ROOT = Path(__file__).resolve().parents[1]
MARKER = '# FineTune documentation translation check'

def main():
    custom = subprocess.run(['git', '-C', str(ROOT), 'config', '--get', 'core.hooksPath'], capture_output=True, text=True).stdout.strip()
    if custom:
        raise SystemExit('An existing core.hooksPath is configured; integrate .githooks/pre-push there without replacing your hooks.')
    path = Path(subprocess.check_output(['git', '-C', str(ROOT), 'rev-parse', '--git-path', 'hooks/pre-push'], text=True).strip())
    if not path.is_absolute(): path = ROOT / path
    if path.exists() and MARKER not in path.read_text():
        raise SystemExit('Existing pre-push hook preserved; integrate .githooks/pre-push manually.')
    path.parent.mkdir(parents=True, exist_ok=True)
    path.write_text((ROOT / '.githooks/pre-push').read_text())
    path.chmod(0o755)
    print('Installed repository-local documentation pre-push check.')

if __name__ == '__main__': main()
