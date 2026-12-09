# Local validation — 2026-12-09

All work stays local. No GitHub pushes, workflow runs, uploads, tags, or releases are authorized by this validation pass.

## Automated checks

- Full non-UI suite on Preview 10: 782 passed, zero failures.
- Full suite after the localization code corrections: 782 passed, zero failures.
- Full suite after the event-tap teardown correction: 783 passed, zero failures. The new native CoreFoundation regression fails before the fix and passes afterward.
- Translation coverage and compiler-extracted key audit: 324 UI keys in Simplified Chinese, Traditional Chinese, Japanese, Korean, and Russian, plus all three OS permission prompts. Placeholder arguments match the English source. English remains the fallback.

## Translation text review

Reviewed the entire six-column translation table for meaning, terminology, placeholders, numbers, and accessibility labels. Corrected:

- Two previously unlocalized dynamic UI strings: the per-app “Not controlled by FineTune” HUD subtitle and Hip-Hop preset name.
- Traditional Chinese icon terminology to 圖示 and profile import terminology to 匯入.
- Chinese earbuds labels to distinguish audio earphones from earplugs.
- Russian device-reconnection phrasing and percentage labels, avoiding incorrect numeric agreement; localized decimal separators in the fixed step labels.

Technical names, device/app names, R&B, API acronyms, and upstream attribution remain invariant where appropriate. This is a machine-assisted review, not independent native-speaker certification.

## Event-tap cleanup finding

The live Preview 10 toggle check changed enabled scroll taps from one to zero and back to one, but retained an extra disabled tap registration. A native CoreFoundation probe showed that removing a run-loop source alone leaves both the source and Mach port valid. Both gesture and media-key teardown paths now explicitly invalidate their source and port, including deinitialization. Verified the installed Preview 11 through the real CoreGraphics tap registry: two taps with media keys and gestures enabled; one after disabling both gestures; zero after disabling media keys as well; two after restoring all three controls. The scroll tap is absent while both gestures are off, rather than retained as a disabled registration. Both HUD choices remained visible throughout.

## Runtime and visual checks

- Installed signed universal Preview 11 at `/Applications/FineTune Scroll.app`, replacing Preview 10. Binary source: clean commit `788d8f0daa8979287c1e14247704712e5706ce6d`. The previous preview was archived; the official FineTune was unchanged.
- Launched the installed app separately in `zh-Hans`, `zh-Hant`, `ja`, `ko`, and `ru`. Inspected popup accessibility labels and visually reviewed General, Audio, Shortcuts (including scrolled lower hotkey controls), Updates, and About in each language. No missing translations, clipped labels, or unreachable controls were observed in those screens at the tested window size. Japanese and Russian longer descriptions wrapped correctly. Device inspector, EQ dialogs, onboarding, and every transient error were reviewed through source/catalog coverage, not exhaustively rendered in every locale.
- Removed all temporary process-language arguments and verified a normal English launch. No stored app-language override exists; system language settings were unchanged. Restored the gesture and media-key switches exercised by this pass. Preserved the user's current Classic HUD selection and other preferences.
- Final state: exactly one canonical installed instance, two registered taps (one enabled scroll tap), no new FineTune crash report since final Preview 11 packaging. No claim is made about long-duration stability.
- CoreAudio and the app agreed on MacBook Pro Speakers as the current output, hardware volume approximately 24.165%, unchanged throughout the language pass. HDMI ceased to be available during this session; audible HDMI and controlled physical-output switching could not be completed. The virtual Zoom output was not selected for testing.
- The user previously confirmed basic Menu bar/Dock scrolling, ordinary-content pass-through, both HUDs with Zoom and multiple windows, near-menu-bar Dock popup placement, and Dock right-click Settings access. These confirmations are retained; full-screen/focus/multiple-display variants remain separate.

## Packaging, workflow, and privacy checks

- Final installed app and DMG pass strict code-signature verification. Hardened runtime and universal architectures were verified during packaging; macOS minimum remains 15.4, upstream automatic-update feed absent. Intentionally unnotarized by user decision.
- DMG SHA-256 matches the clean-source manifest: `0fc78e06812dba2a5648118062c76ce3ecd7aea2de3128df55ea5bf4d62c5e46`.
- Both local GitHub Actions YAML files parse successfully. No hosted workflow, secret, credential, or published download was tested or changed.
- Repository-local author and committer identity audit passes for the local fork commits. Both push URLs remain disabled. Local `main` matches cached `origin/main`; no fetch or verification against current live upstream was performed.
- Full test results: `/tmp/finetune-scroll-baseline/Logs/Test/Test-FineTune-2026.12.09_12-42-21-+0800.xcresult`; summary reports 783 tests, zero failed, zero skipped, and no runtime warnings. The suite uses `-skip-testing:FineTuneUITests`: that target has no tracked test sources. Native UI checks above were performed separately.
- Compiler-extracted localization audit was rerun against the final Debug intermediates and passed all 324 keys in all five locales.

## Remaining manual acceptance

Physical wheel timing/natural-scroll combinations, all Dock positions and auto-hide arrangements, full-screen Zoom focus retention, audible HDMI behavior, real sleep/wake/session switching, OS Accessibility revocation/regrant, and installation on a separate Mac are distinct acceptance checks. Automated or visual checks must not be reported as proof of those scenarios.
