# Preview 14 GitHub publication review

**Status: publication approved by the user on 2026-12-09 after testing the final DMG.**

The Preview 14 download was removed from GitHub Releases. Its [source tag](https://github.com/shrill3713/FineTune/tree/v1.9.1-scroll-preview.14) remains available. The repository landing branch is `finetune-scroll-preview`; `main` remains at the upstream baseline. The tag below records the exact binary source, with later documentation-only commits on the landing branch.

## Approved publication

| Item | Approved value |
| --- | --- |
| Destination | `shrill3713/FineTune` |
| Source branch | Existing `finetune-scroll-preview`, including the README credit/offline clarification and local validation documentation |
| Release title | FineTune Scroll 1.9.1 — Preview 14 |
| Release type | Prerelease |
| Source tag | `v1.9.1-scroll-preview.14` |
| Tag target / binary source | `d4582ded3862be194731831bdb422dcc0a2d26b4` |
| DMG | `FineTune-Scroll-1.9.1-preview.14-universal.dmg` |
| SHA-256 | `16614602ba538ee64379668d0981a045a347f98e8a8fce25531f2182e7fa2955` |
| Additional assets | `SHA256SUMS.txt`, `manifest.json` |
| Release body | [Exact prepared release notes](releases/preview-14.md) |

The DMG, checksums, manifest, and a copy of the release notes are in local `build/preview/`. The manifest records a clean source tree, universal architecture, signing enabled, notarization disabled, and `publicationApproved: true` (recording the user’s final approval without rebuilding or changing the DMG). The tag targets the exact binary source commit; later documentation-only commits on the source branch do not change that binary.

## Publication authorization

The user's “all looks good. Please publish.” authorizes the source branch, exact binary-source tag, signed/unnotarized DMG prerelease, checksums, manifest, and existing CI workflow. Only the fork's origin push URL is enabled; upstream pushes remain disabled. No signing workflow or credential upload is needed because the approved artifact was signed locally.

Publication verifies the repository, tag target, release links, downloadable asset checksum, and signature. GitHub CI runs for the published source branch; its result is checked separately from the already-passing local suite.

No upstream branches, patches, PRs, or maintainer messages are prepared. The language module merely avoids fork-specific dependencies so a future contribution can be extracted cleanly.

## Tests and outstanding acceptance

[Preview 14 validation](LOCAL-VALIDATION-PREVIEW14.md) records the 792-test suite, 335-key translation audit, installed-language checks, signing, and runtime observations. Hardware limitations are explicitly included in the release body for review. The user approved publication as a preview with those disclosed limitations; approval does not convert them into passed checks.
