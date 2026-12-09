# Preview 12 GitHub publication review

Superseded by [Preview 13 publication review](GITHUB-PREVIEW13-REVIEW.md). This file records the previous candidate and is not the current publication proposal.

**Status: prepared locally; publication approval still required.** No pushes, tags, uploaded assets, hosted workflow runs, releases, or upstream submissions were performed.

## Exact proposed publication

| Item | Proposed value |
| --- | --- |
| Destination | `shrill3713/FineTune` |
| Source branch | Existing `finetune-scroll-preview`, including its local validation documentation |
| Release title | FineTune Scroll 1.9.1 — Preview 12 |
| Release type | Prerelease |
| Proposed tag (not created) | `v1.9.1-scroll-preview.12` |
| Tag target / binary source | `e29fd0d65969ceb4f90807c21b6aeec60f2d3d30` |
| DMG | `FineTune-Scroll-1.9.1-preview.12-universal.dmg` |
| SHA-256 | `85391aebeeb0b4f9cdc09dd7bb8b2ff8c8a555e8e5c03cfea4739e6d6827dcd0` |
| Additional assets | `SHA256SUMS.txt`, `manifest.json` |
| Release body | [Exact prepared release notes](releases/preview-12.md) |

The DMG, checksums, manifest, and a copy of the release notes are in local `build/preview/`. The manifest records a clean source tree, universal architecture, signing enabled, notarization disabled, and `publicationApproved: false`. The tag targets the exact binary source commit; later documentation-only commits on the source branch do not change that binary.

## Approval boundary

The next action requires the user's explicit publication approval. Until then both remote push URLs remain disabled. On approval, recheck the clean working tree, author/committer privacy, tag availability, exact artifact checksum/signature, and destination before pushing the source branch and creating the approved tag/prerelease. Pushing this branch will trigger its existing CI workflow, including test-result artifact upload; no such run has occurred here.

After publication, verify the public repository, source tag, release links, downloaded DMG checksum, and asset availability. Those checks cannot be completed before publication and are not claimed as passed.

No upstream branches, patches, PRs, or maintainer messages are prepared. The language module merely avoids fork-specific dependencies so a future contribution can be extracted cleanly.

## Tests and outstanding acceptance

[Preview 12 validation](LOCAL-VALIDATION-PREVIEW12.md) records the 790-test suite, 335-key translation audit, installed-language checks, signing, and runtime observations. Hardware limitations are explicitly included in the release body for review. Approval would accept publication as a preview with those disclosed limitations; it does not convert them into passed checks.
