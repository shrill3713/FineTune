# Product documentation language parity

Current public product text is maintained in English, Simplified Chinese (`zh-CN`), Traditional Chinese (`zh-TW`), Japanese (`ja`), Korean (`ko`), and Russian (`ru`). App catalogs use `zh-Hans` / `zh-Hant` for the corresponding Chinese scripts. Archived upstream READMEs and internal engineering reports are outside this documentation translation requirement.

## Updating public text

1. Edit the canonical English overview in `docs/readme/README.md`, guide in `docs/usage/README.md`, or registered release note and every corresponding translation. Keep stable `l10n` block markers; add/remove/reorder the same blocks in all six files. Translate every heading, paragraph, list item, link label and image description. Keep technical identifiers, URLs, commands, versions and checksums unchanged.
2. Review wording against the app's translation table. Every document must retain the machine-assisted/awaiting-human-review notice. Automated checks are not native-speaker certification.
3. For each completed locale, record the English revision with `python3 scripts/record_doc_source.py --document readme --locale zh-CN --translation-updated` (or `--document usage`, the release document ID, and the appropriate locale). Do not acknowledge a translation that has not been updated/reviewed. This explicit acknowledgement can be misused; it is a process guard, not semantic proof.
4. Generate the root README with `python3 scripts/render_readme.py`. Do not edit the generated file directly. Run `python3 scripts/check_docs_translations.py` and `python3 -m unittest discover -s tests -v`. New public release-note files must be registered with all five translations. Previews 12 and 13 are historical, unpublished note snapshots.
5. Commit the English and translated changes together. Install the checkout-local hook once with `python3 scripts/install_doc_hooks.py`. It validates committed revisions on push, so uncommitted translations cannot mask an incomplete commit. It preserves other hooks and global configuration. No GitHub branch restrictions were added; manual bypasses and out-of-band GitHub edits remain possible and must not be used for incomplete product-text updates.

## Release-note publication

Set up email privacy in each checkout used to publish to `shrill3713/FineTune`. Configure the verified GitHub `noreply` address as the repository-local `user.email`, run `python3 scripts/check_email_privacy.py --setup` in a private terminal, and install the hooks with `python3 scripts/install_doc_hooks.py`. Setup accepts the previous email through a hidden prompt and stores a fingerprint in local Git configuration. The hooks verify both commit identities and check outgoing commit and tag metadata. Use the release publisher below so it checks the release text before sending it to GitHub. Refer to any match as “the previous email address” in notes, logs, and support requests.

`python3 scripts/render_release_notes.py --release 1.9.2-scroll --revision HEAD --output /tmp/finetune-release-notes.md` validates all registered documentation and generates six expandable language sections, with English open by default. Rendering preserves the configured language and change order.

After pushing the complete committed documentation, run `python3 scripts/publish_release_notes.py --release 1.9.2-scroll --repo shrill3713/FineTune`. It requires a clean checkout, validates the committed content and app catalogs, verifies that the fork's public branch matches that commit, and updates the existing release body in one operation. The default mode does not create releases, change tags, upload assets, or rebuild the app. Its dry-run mode renders without a network mutation.

For a newly built release, keep the verified DMG, checksum, and rendered notes together for approval. After approval, push a tag at the exact binary source and create a GitHub draft using that tag. Upload the DMG and checksum. Compare the draft notes and downloaded assets with the approved files before publishing. Keep the build manifest, logs, and test results private.

The historical release-reuse workflow requires the original release and its assets to still be on GitHub. Both 1.9.1 release entries were removed, so their retained source tags are useful for history only.

CI runs documentation checks/tests on Linux and retains the macOS build/test job with a compiler-extracted localization audit. This document describes engineering maintenance and is intentionally outside the public product-translation set.
