# Preview 12 local validation — 2026-12-09

## Implementation

The language module reads and writes only the running app's persistent `AppleLanguages` preference. It does not add a second language setting to the audio JSON. Supported choices use native language names. External regional preferences are recognized; unsupported overrides are retained until explicitly changed. System Default removes the app override. The model records launch-time preferences so pending changes can be reversed exactly, including regional identifiers and preference ordering.

A normal, user-controlled restart applies the language consistently through native bundle localization. A bundled helper waits for the original PID to exit before opening the same application; it times out without launching if shutdown does not complete. Helper-start failure leaves the current app running. The existing termination path flushes pending settings and removes interception. The language module contains no fork names, bundle IDs, release URLs, or audio-engine dependencies. No upstream submission work was prepared.

## Full test suite

- Final full available non-UI suite: **790 passed, zero failed, zero skipped, no runtime warnings**.
- Result: `/tmp/finetune-scroll-baseline/Logs/Test/Test-FineTune-2026.12.09_16-01-04-+0800.xcresult`.
- Command uses `-skip-testing:FineTuneUITests`; that target has no tracked test sources. Native UI inspection was performed separately.
- New tests cover persistence, inherited global-preference exclusion, System Default, regional/unsupported/external preferences, pending-state cancellation, next-launch behavior, write failure, language survival through an actual audio-settings reset using isolated storage, and helper-before-termination/error ordering.
- Existing gesture input, AX containment/threading, event-tap cleanup, Classic/Tahoe HUD, popup placement, Dock Settings, and audio-action regressions remain passing.

## Translation review and installed UI

- All **335 catalog keys** pass five-language completeness and placeholder validation, including compiler-extracted final Debug strings. All three permission prompts remain translated.
- Eleven new strings were reviewed in Simplified Chinese, Traditional Chinese, Japanese, Korean, and Russian. Proper language names remain native/invariant.
- Used the installed selector to exercise explicit English, 简体中文, 繁體中文, 日本語, 한국어, Русский, then System Default. Each restart produced the corresponding popup, native menu labels, accessibility text, and General settings language. No temporary command-line language overrides were used.
- Inspected the selector description, native-name menu, restart prompt, and deferred pending notice in all six languages. Russian prompts adapt to vertically stacked action buttons; long descriptions wrap. No clipped labels were observed. Scrolling reaches the lower General/Reset controls.
- Verified Later retains the current UI language, the pending Restart Now action works, and reselecting the original System Default removes the pending notice without restarting.
- The initial UI pass found a duplicate accessibility label on the Picker. Removed the redundant modifier, reran the full suite, rebuilt, and reinstalled. Final native AX inspection confirms a single “Language” description.
- The final visual correction changes only that modifier. All language/restart behavior was exercised immediately before it; the final installed build was reinspected in English after replacement.
- Review is machine-assisted, not independent native-speaker certification. Other app surfaces retain the prior five-language review recorded in the December 9 validation report; not every transient error or device-specific dialog was visually rendered in every locale.

## Runtime, preferences, and available hardware

- Relaunch process sampling at approximately 100 ms intervals over four minutes observed at most **one** canonical installed instance, with one → zero → one transitions during sampled restarts. This sampling supplements the helper's explicit wait-for-exit implementation; it is not a continuous timing proof.
- Final state: one installed Preview 12 process, two app event taps, one enabled scroll tap. Both gestures and media-key control remain enabled; Classic HUD, system appearance, and compact popup preferences remain unchanged. Both HUD choices were visible without an Accessibility warning before the final cosmetic rebuild; the final process's installed taps establish effective interception access.
- Restored System Default; no app-specific language override or language launch arguments remain. System preferred languages remain `en-AU`, `zh-Hans-AU`; normal UI is English.
- Built-in speakers remained the current output at approximately **34.165%**, unchanged through this pass. No EQ, volume, routing, or input settings were changed for testing.
- One active physical display. Available output UI showed built-in speakers and the virtual Zoom device; the virtual device was not selected. HDMI and controlled physical-output switching could not be tested.
- No new FineTune crash report appeared from the first Preview 12 installation through final verification. This does not establish long-duration stability.
- Physical-wheel timing/natural-scroll variants, all Dock positions/auto-hide arrangements, full-screen Zoom focus retention, multiple displays, audible HDMI, sleep/wake/session changes, live permission revocation/regrant, and installation on another Mac remain pending.

## Final package and publication boundary

- Signed universal Preview 12 replaces Preview 11 at `/Applications/FineTune Scroll.app`. Previous previews are recoverable ZIP archives; generated duplicate apps/installers were cleaned. Official FineTune was unchanged and was not running.
- Final binary source: clean commit `e29fd0d65969ceb4f90807c21b6aeec60f2d3d30`.
- App and DMG pass strict signature verification. Both Intel and Apple Silicon architectures are present; hardened runtime was signed during packaging; macOS minimum remains 15.4; upstream update feed absent; language helper and compiled locales are packaged.
- Intentionally unnotarized. DMG SHA-256 matches the manifest: `85391aebeeb0b4f9cdc09dd7bb8b2ff8c8a555e8e5c03cfea4739e6d6827dcd0`.
- [GitHub review](GITHUB-PREVIEW12-REVIEW.md) and [exact release body](releases/preview-12.md) are prepared locally. The proposed tag is not created. No pushes, uploads, hosted workflow runs, releases, upstream branches, PRs, or messages were performed.
- Repository-local generic author/committer identity remains required for every new commit; global Git configuration remains unchanged. Both remote push URLs remain disabled. Local main remains at the cached upstream baseline, without a live upstream fetch.
