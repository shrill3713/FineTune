# Preview 14 GitHub publication review

**Status: prepared locally; publication approval still required.** No pushes, tags, uploaded assets, hosted workflow runs, releases, or upstream submissions were performed.

## Exact proposed publication

| Item | Proposed value |
| --- | --- |
| Destination | `shrill3713/FineTune` |
| Source branch | Existing `finetune-scroll-preview`, including the README credit/offline clarification and local validation documentation |
| Release title | FineTune Scroll 1.9.1 — Preview 14 |
| Release type | Prerelease |
| Proposed tag (not created) | `v1.9.1-scroll-preview.14` |
| Tag target / binary source | `d4582ded3862be194731831bdb422dcc0a2d26b4` |
| DMG | `FineTune-Scroll-1.9.1-preview.14-universal.dmg` |
| SHA-256 | `16614602ba538ee64379668d0981a045a347f98e8a8fce25531f2182e7fa2955` |
| Additional assets | `SHA256SUMS.txt`, `manifest.json` |
| Release body | [Exact prepared release notes](releases/preview-14.md) |

The DMG, checksums, manifest, and a copy of the release notes are in local `build/preview/`. The manifest records a clean source tree, universal architecture, signing enabled, notarization disabled, and `publicationApproved: false`. The tag targets the exact binary source commit; later documentation-only commits on the source branch do not change that binary.

## Approval boundary

The next action requires the user's explicit publication approval. Until then both remote push URLs remain disabled. On approval, recheck the clean working tree, author/committer privacy, tag availability, exact artifact checksum/signature, and destination before pushing the source branch and creating the approved tag/prerelease. Pushing this branch will trigger its existing CI workflow, including test-result artifact upload; no such run has occurred here.

After publication, verify the public repository, source tag, release links, downloaded DMG checksum, and asset availability. Those checks cannot be completed before publication and are not claimed as passed.

No upstream branches, patches, PRs, or maintainer messages are prepared. The language module merely avoids fork-specific dependencies so a future contribution can be extracted cleanly.

## Tests and outstanding acceptance

[Preview 14 validation](LOCAL-VALIDATION-PREVIEW14.md) records the 792-test suite, 335-key translation audit, installed-language checks, signing, and runtime observations. Hardware limitations are explicitly included in the release body for review. Approval would accept publication as a preview with those disclosed limitations; it does not convert them into passed checks.
