#!/usr/bin/env python3
"""Check outgoing Git metadata and release text against a private local email fingerprint."""

import argparse
import getpass
import hashlib
import re
import subprocess
import sys
import warnings


CONFIG_KEY = 'finetune.privateEmailFingerprint'
EMAIL = re.compile(
    rb"[a-z0-9.!#$%&'*+/=?^_`{|}~-]+@[a-z0-9-]+(?:\.[a-z0-9-]+)+", re.IGNORECASE
)
NOREPLY = re.compile(rb'[0-9]+\+[a-z0-9-]+@users\.noreply\.github\.com', re.IGNORECASE)


def git(*args, probe=False):
    result = subprocess.run(['git', '--no-replace-objects', *args], capture_output=True)
    if result.returncode == 0:
        return result.stdout
    if probe:
        return None
    raise ValueError(f'Email privacy check could not run git {args[0]}.')


def fingerprint(email):
    return hashlib.sha256(email.lower()).hexdigest()


def private_email_fingerprint(required=False):
    value = git('config', '--local', '--get', CONFIG_KEY, probe=True)
    if value is None:
        if required:
            raise ValueError('Set up the local email privacy check before publishing.')
        return None
    value = value.decode('ascii', errors='replace').strip()
    if not re.fullmatch('[0-9a-f]{64}', value):
        raise ValueError('The local email privacy fingerprint is invalid.')
    return value


def count_matches(content, blocked):
    return sum(fingerprint(match.group()) == blocked for match in EMAIL.finditer(content))


def check_commit_identity():
    configured = git('config', '--local', '--get', 'user.email', probe=True)
    if configured is None or not NOREPLY.fullmatch(configured.strip()):
        raise ValueError('Configure the repository-local GitHub noreply address before committing.')
    expected = b'<' + configured.strip().lower() + b'>'
    for field, variable in [('author', 'GIT_AUTHOR_IDENT'), ('committer', 'GIT_COMMITTER_IDENT')]:
        identity = git('var', variable).rsplit(b' ', 2)[0]
        if not identity.lower().endswith(b' ' + expected):
            raise ValueError(f'The effective commit {field} must use the configured GitHub noreply address.')


def check_push(updates, blocked):
    rejected = []
    for line in updates:
        _, new, ref, old = line.split()
        if not new.strip('0'):
            continue
        ref_matches = count_matches(ref.encode(), blocked)
        matches = ref_matches
        target = new
        while git('cat-file', '-t', target).strip() == b'tag':
            tag = git('cat-file', 'tag', target)
            matches += count_matches(tag, blocked)
            target = tag.splitlines()[0].removeprefix(b'object ').decode('ascii')
        if git('cat-file', '-t', target).strip() == b'commit':
            revisions = [target]
            if old.strip('0'):
                baseline = git('rev-parse', '--verify', '--quiet', f'{old}^{{commit}}', probe=True)
                if baseline is not None:
                    revisions.append('^' + baseline.decode('ascii').strip())
            history = git('log', '--no-notes', '--no-show-signature',
                          '--format=%an <%ae>%n%cn <%ce>%n%B', *revisions, '--')
            matches += count_matches(history, blocked)
        if matches:
            label = '[redacted ref]' if ref_matches else ref
            rejected.append(f'{label} ({matches})')
    if rejected:
        raise ValueError('Previous email address found. Matches by ref: ' + ', '.join(rejected) + '.')


def check_release_text(*fields, required=False):
    blocked = private_email_fingerprint(required)
    if blocked is None:
        return
    matches = sum(count_matches(field.encode(), blocked) for field in fields)
    if matches:
        raise ValueError(f'Previous email address found in release text ({matches} matches).')


def configure(email):
    if not EMAIL.fullmatch(email):
        raise ValueError('Enter one valid email address.')
    check_commit_identity()
    git('config', '--local', CONFIG_KEY, fingerprint(email))
    git('config', '--local', 'user.useConfigOnly', 'true')


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    modes = parser.add_mutually_exclusive_group(required=True)
    modes.add_argument('--setup', action='store_true')
    modes.add_argument('--commit', action='store_true')
    modes.add_argument('--pre-push', action='store_true')
    args = parser.parse_args()
    try:
        if args.setup:
            if not sys.stdin.isatty():
                raise ValueError('Run email privacy setup in a private interactive terminal.')
            with warnings.catch_warnings():
                warnings.simplefilter('error', getpass.GetPassWarning)
                email = getpass.getpass('Previous email address (hidden): ').strip().encode()
            configure(email)
        elif (blocked := private_email_fingerprint()) is not None:
            if args.commit:
                check_commit_identity()
            else:
                check_push(sys.stdin, blocked)
    except (EOFError, getpass.GetPassWarning):
        print('Could not read the previous email address with terminal echo disabled.', file=sys.stderr)
        return 1
    except ValueError as error:
        print(error, file=sys.stderr)
        return 1
    return 0


if __name__ == '__main__':
    sys.exit(main())
