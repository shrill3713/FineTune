# Product documentation language parity

Current public product text is maintained in English, Simplified Chinese (`zh-CN`), Traditional Chinese (`zh-TW`), Japanese (`ja`), Korean (`ko`), and Russian (`ru`). App catalogs use `zh-Hans` / `zh-Hant` for the corresponding Chinese scripts. Archived upstream READMEs and internal engineering reports are outside this documentation translation requirement.

## Updating public text

1. Edit the canonical English README or registered release note and every corresponding translation. Keep stable `l10n` block markers; add/remove/reorder the same blocks in all six files. Translate every heading, paragraph, list item, link label and image description. Keep technical identifiers, URLs, commands, versions and checksums unchanged.
2. Review wording against the app's translation table. Every document must retain the machine-assisted/awaiting-human-review notice. Automated checks are not native-speaker certification.
3. For each completed locale, record the English revision with `python3 scripts/record_doc_source.py --document readme --locale zh-CN --translation-updated` (or the release document ID and appropriate locale). Do not acknowledge a translation that has not been updated/reviewed. This explicit acknowledgement can be misused; it is a process guard, not semantic proof.
4. Run `python3 scripts/check_docs_translations.py` and `python3 -m unittest discover -s tests -v`. New public release-note files must be registered with all five translations. Previews 12 and 13 are historical, unpublished note snapshots.
5. Commit the English and translated changes together. Install the checkout-local hook once with `python3 scripts/install_doc_hooks.py`. It validates committed revisions on push, so uncommitted translations cannot mask an incomplete commit. It preserves other hooks and global configuration. No GitHub branch restrictions were added; manual bypasses and out-of-band GitHub edits remain possible and must not be used for incomplete product-text updates.

## Release-note publication

`python3 scripts/render_release_notes.py --release preview-14 --revision HEAD --output /tmp/preview-14-notes.md` validates all registered documentation before generating English plus five complete expandable translations. It preserves the required leading changes: scrolling, language selection, restart behavior.

After pushing the complete committed documentation, run `python3 scripts/publish_release_notes.py --release preview-14 --repo shrill3713/FineTune`. It requires a clean checkout, validates the committed content and app catalogs, verifies that the fork's public branch matches that commit, and updates the existing release body in one operation. The default mode does not create releases, change tags, upload assets, or rebuild the app. Its dry-run mode renders without a network mutation.

To create an approved release reusing an existing download, register `binarySource`, `assetSourceTag`, and `title` alongside its six note versions. Create and push an annotated tag at that exact binary source, then use `python3 scripts/publish_release_notes.py --release 1.9.1-scroll --create-release --assets-dir /path/to/verified-assets --latest`. The assets directory must contain exactly the original DMG, checksum and manifest. Creation verifies all original asset bytes, manifest source, both remote tags, and complete notes before staging a draft. It publishes only after verifying the draft's full body and all assets, then verifies Latest status and preservation of the original preview. It refuses to overwrite an existing release; an interrupted draft requires inspection before any retry. It never rebuilds an app or moves a tag.

CI runs documentation checks/tests on Linux and retains the macOS build/test job with a compiler-extracted localization audit. This document describes engineering maintenance and is intentionally outside the public product-translation set.
