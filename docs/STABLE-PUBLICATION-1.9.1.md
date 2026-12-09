# Stable release 1.9.1 — publication validation

Internal engineering record; outside the public translation requirement.

The user approved a stable tag and release reusing the existing signed Preview 14 download. The app/installer retain their build labels. New stable tag: `v1.9.1-scroll`; exact binary source remains `d4582ded3862be194731831bdb422dcc0a2d26b4`. The existing preview tag and release are preserved. The stable release is explicitly marked non-prerelease and Latest.

Public wording in all six READMEs and stable-release notes says the added features were tested only on Apple Silicon (M-series) Macs, Intel functionality remains unverified, and the download includes both architectures. Validation reports 792 locally passing app tests, without implying hosted CI passed. Machine-assisted translation notices and the remaining hardware limitations are retained.

GitHub macOS CI retry attempt 2 was cancelled at the user's request while awaiting a runner. Documentation CI passed. Queue details belong in this engineering record, not the public release notes. The publication commit uses `[skip ci]` to respect the cancellation; future CI checks remain enabled, including all documentation and publication tests.

Completed preparation checks:

- 19 documentation/publication tests pass: complete translations, stale/missing/untranslated blocks, committed pre-push snapshots, source/checksum/link integrity, stable-release registration and ordering, unchanged assets, mismatched source manifests/tags, refusing existing releases, and withholding publication for incomplete drafts.
- All 335 application localization keys in five locales pass completeness and placeholder checks. No app text or source changed; no app build/test host was launched.
- GitHub Markdown rendering confirms five complete expandable translations, all native language labels and matching checksums.
- Original DMG, checksum file and manifest were downloaded from the published preview and each verified against its published SHA-256 and byte length. DMG SHA-256 remains `16614602ba538ee64379668d0981a045a347f98e8a8fce25531f2182e7fa2955`.
- The guarded publisher checks both tags against the manifest's exact clean source, stages all six note versions and all three assets in a draft, and verifies the complete draft before making it public. It verifies stable/Latest status and preservation of the original preview afterward.

Temporary publication downloads are removed after public verification. No installer is mounted, no app is installed or launched, and the previously cleared preferences/permissions are not restored. Actual publication verification is recorded in a checkout-local receipt under `.git/`.
