# Stable-release readiness — 2026-12-09

This internal engineering report is outside the public translation requirement. The installed/published app remains signed, unnotarized Preview 14. This pass does not promote it to stable, rebuild its signed release package, or publish source changes.

## Resolved locally

### Display-dependent CI test

Downloaded the failed GitHub run 48265497037 result bundle. It contains 791 passing tests and one failing test: `MenuBarPopupControllerTests.resizeAndSwitchPlacement()`. Its three failed assertions show AppKit constraining a titled panel to the CI virtual machine's actual display: the first expected origin `(932, 262)` becomes `(932, 137)`, and the manually positioned menu-bar frame is constrained too. This is independent of the controller's queued Dock correction.

The test injected a fixed 1440×830 usable area even though the native window lived on a different physical/virtual display. Reproduced the same mismatch on this Mac by temporarily injecting a usable area above the attached display. The real popup suite failed with the same frame constraint pattern. That temporary mutation was removed.

The native integration test now uses the attached screen's actual usable frame, sizes its test windows to fit, and uses whole-point origins to avoid AppKit rounding half-point coordinates. It still checks content resizing, cancellation of a pending Dock correction when switching to menu-bar placement, and return to Dock placement. Synthetic negative/stacked display frames and oversized panels remain covered by the separate pure geometry cases. No assertions were removed, no test was skipped, and production popup behavior is unchanged.

Twenty repetitions of the popup suite pass, including all twenty runs of the original failing resize/switch test. Full final app suite: **792 passed, zero failed, zero skipped, no runtime warnings**. Hosted verification of the corrected test remains pending because these changes are local.

### Xcode resource configuration

Static analysis exposed a warning that the target's explicit `Info.plist` was also included by the synchronized source folder as a copied resource. Added a target membership exception for that file while retaining `INFOPLIST_FILE = FineTune/Info.plist`. Rebuilt and reran the full suite. The warning is gone; processed bundle identity, minimum OS and audio privacy descriptions remain present, and all five compiled UI/permission translations remain bundled. English uses the source-key fallback.

Static analysis succeeds with no source analyzer findings. Xcode's informational “Metadata extraction skipped, no AppIntents.framework dependency found” warning remains; this app does not declare App Intents. No framework was added merely to suppress that message.

## Completed checks

| Check | Result |
| --- | --- |
| Full available app suite after final project/test edits | 792 passed; no failures, skips or runtime warnings |
| Popup suite stress | 20 repetitions pass; original failing test passes in every repetition |
| Static analysis | Succeeded; no source analyzer findings |
| Universal Release validation build | Unsigned local build succeeds for arm64 and x86_64; macOS 15.4 minimum, release identity and five-language UI/permission bundles retained; not installed or published |
| Documentation checker tests | 11 passed, including committed-revision hook checks |
| Six-language README/release parity | Passed; public English/translations unchanged during this pass |
| App localization + compiler-extracted UI audit | All 335 keys and placeholder checks pass in five locales |
| Installed settings inspection | One Settings command; gear opens settings; all seven language choices present; System Default retained; Extra-Fine and both HUD choices present; both gesture toggles enabled without an Accessibility warning |
| Effective interception diagnostic | Installed process has two event taps, including one enabled scroll tap |
| Installed app identity/package | Preview 14; macOS 15.4 minimum; strict deep signature verification passes; arm64 and x86_64 present; upstream feed absent |
| Existing DMG | hdiutil verification and original SHA-256 pass; no asset replacement |
| Crash reports | No new installed-app crash reports; latest recorded report remains the earlier Preview 7 failure |
| Short runtime observation | Same installed PID in all 24 samples over 116 seconds; already running over 46 minutes at sample start; observed CPU 0.9–2.8%, RSS approximately 100–104 MiB |

The runtime sample is a short observation, not proof of long-term stability or leak freedom. No deliberate audio playback or volume/output changes were performed during this inspection. The test host uses its isolated settings directory and does not start competing audio monitors.

The unsigned universal validation app was archived as `build/diagnostic/FineTune-Scroll-readiness-universal-unsigned.zip` after verification, and its raw Release app bundle removed to avoid a duplicate selectable installation. The installed signed app was not replaced.

Final local result bundle: `/tmp/finetune-readiness-verified-full.xcresult`. Repeated popup result: `/tmp/finetune-readiness-popup-green2.xcresult`. Static-analysis log: `/tmp/finetune-readiness-verified-analyze.log`. Original downloaded CI result: `/tmp/finetune-ci-48265497037`.

## Still required before a broad stable claim

- Run hosted CI against the local correction after a source push. The earlier public documentation job passed; that does not establish the corrected macOS job passed.
- Physical mouse validation across every Dock position, auto-hide, open menus/panels, natural scrolling and input-device combinations. Basic bar-only scrolling and both HUDs were previously user-confirmed; the full matrix remains separate.
- Actual output switching and audible HDMI software-volume validation. This Mac currently exposes built-in speakers/microphone and ZoomAudioDevice, with one built-in display; no HDMI endpoint is attached.
- Multiple physical displays and full-screen Zoom focus retention. Prior user confirmation covered Zoom/multiple windows, without explicitly establishing full-screen focus or multiple physical screens.
- Real permission revocation/regrant, sleep/wake and login/session switching. Unit lifecycle/permission cases pass, but that does not establish the OS-level scenarios. This pass did not revoke access, suspend the working Mac, or log the user out.
- Independent Mac installation through the signed/unnotarized Open Anyway flow; Intel runtime testing and macOS 15.4 compatibility testing if retaining broad platform claims.
- Longer normal-use audio observation and fluent-speaker review. Machine-assisted translation notices remain accurate.

No public README/release text, upstream material, release tag, binary source hash, checksum or published asset changed. Local fixes can be reviewed and committed without a new app download; a future stable package must record its own exact tested source revision.
