#!/usr/bin/env python3
"""Install this checkout's documentation and email privacy checks."""
from pathlib import Path
from shutil import copyfile
import subprocess

ROOT = Path(__file__).resolve().parents[1]
HOOKS = {
    'pre-push': '# FineTune documentation translation check',
    'pre-commit': '# FineTune commit email privacy check',
}

def main():
    custom = subprocess.run(['git', '-C', str(ROOT), 'config', '--get', 'core.hooksPath'], capture_output=True, text=True).stdout.strip()
    if custom:
        raise SystemExit('An existing core.hooksPath is configured. Integrate the checks in .githooks there.')
    paths = {}
    for name, marker in HOOKS.items():
        path = Path(subprocess.check_output(
            ['git', '-C', str(ROOT), 'rev-parse', '--git-path', f'hooks/{name}'], text=True
        ).strip())
        if not path.is_absolute():
            path = ROOT / path
        if path.exists() and marker not in path.read_text():
            raise SystemExit(f'Existing {name} hook preserved. Integrate .githooks/{name} manually.')
        paths[name] = path
    hook_directory = paths['pre-commit'].parent
    hook_directory.mkdir(parents=True, exist_ok=True)
    copyfile(ROOT / 'scripts/check_email_privacy.py', hook_directory / 'check_email_privacy.py')
    for name, path in paths.items():
        path.write_text((ROOT / '.githooks' / name).read_text())
        path.chmod(0o755)
    print('Installed repository-local documentation and email privacy hooks.')

if __name__ == '__main__': main()
