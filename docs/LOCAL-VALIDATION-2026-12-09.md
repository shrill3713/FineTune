# Local validation — 2026-12-09

All work stays local. No GitHub pushes, workflow runs, uploads, tags, or releases are authorized by this validation pass.

## Automated checks

- Full non-UI suite on Preview 10: 782 passed, zero failures.
- Full suite after the localization code corrections: 782 passed, zero failures.
- Translation coverage and compiler-extracted key audit: 324 UI keys in Simplified Chinese, Traditional Chinese, Japanese, Korean, and Russian, plus all three OS permission prompts. Placeholder arguments match the English source. English remains the fallback.

## Translation text review

Reviewed the entire six-column translation table for meaning, terminology, placeholders, numbers, and accessibility labels. Corrected:

- Two previously unlocalized dynamic UI strings: the per-app “Not controlled by FineTune” HUD subtitle and Hip-Hop preset name.
- Traditional Chinese icon terminology to 圖示 and profile import terminology to 匯入.
- Chinese earbuds labels to distinguish audio earphones from earplugs.
- Russian device-reconnection phrasing and percentage labels, avoiding incorrect numeric agreement; localized decimal separators in the fixed step labels.

Technical names, device/app names, R&B, API acronyms, and upstream attribution remain invariant where appropriate. This is a machine-assisted review, not independent native-speaker certification.

## Runtime and visual checks

Results will be recorded after examining the reviewed build. Temporary process-language overrides will be removed after the review; normal launch preferences and original gesture settings will be restored.

## Remaining manual acceptance

Physical wheel timing/natural-scroll combinations, all Dock positions and auto-hide arrangements, full-screen Zoom focus retention, audible HDMI behavior, real sleep/wake/session switching, OS Accessibility revocation/regrant, and installation on a separate Mac are distinct acceptance checks. Automated or visual checks must not be reported as proof of those scenarios.
