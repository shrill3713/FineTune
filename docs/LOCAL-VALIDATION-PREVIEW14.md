# Preview 14 local validation — 2026-12-09

## Settings menu correction

Confirmed two Settings… items in Preview 13's native FineTune application menu before the fix. The app declares its real Settings scene while FluidMenuBarExtra 1.5.1 supplies an empty Settings placeholder. Applied `.commandsRemoved()` to the library scene, retaining the real app scene and existing OpenSettingsAction wiring. No dependency checkout or native menu-title filtering was modified.

The installed Preview 14 native menu now contains exactly one app Settings… command. Clicking it opens the full build-14 Settings window. Closed the window, reopened it with Command-comma, closed again and reopened through the popup gear; each route produced the same functional settings scene. Checked the menu again after these operations: one entry.

Performed a controlled cold relaunch, confirming the old PID exited before launching exactly one new installed process. Reinspected the native menu afterward: one Settings… command; it still opens the complete Settings window. General, Updates and Shortcuts tabs were inspected. Updates retains Open GitHub Releases without a version comparison or automatic installer. Extra-Fine, both HUD choices, and the saved gesture controls remain present without an Accessibility warning.

Native Dock-menu action dispatch, preserved left-click popup routing, and cold Settings-request registration tests pass in the full suite. Physical Dock right-click was not repeated through computer use because the tool does not expose the windowless Dock surface; this route was previously user-confirmed. Its implementation is unchanged, and the same popup-supplied OpenSettingsAction was exercised through the gear.

## Full test suite

- **792 passed, zero failed, zero skipped, no runtime warnings**.
- Result: `/tmp/finetune-scroll-baseline/Logs/Test/Test-FineTune-2026.12.09_16-41-41-+0800.xcresult`.
- Full available non-UI suite; the empty FineTuneUITests target is excluded. Native menu inspection above covers the specific duplicate-command regression that unit action tests alone do not establish.
- Existing language/restart, keyboard-step, gesture, HUD, popup, event-tap and audio tests remain passing.

## README and translation review

- Added the requested linked FineTune v1.9.0 credit immediately after the opening description. Local upstream baseline `2285279` differs from tag v1.9.0 only in appcast.xml, confirming the attribution version; original app source/project match that release.
- Added Internet and updates text: core local audio/UI features work offline; AutoEQ downloads uncached resources, may load at startup, and refreshes a catalog older than seven days; cached/imported profiles remain local. The manual GitHub release-page button does not compare versions or install updates.
- Network statements were checked against AutoEQFetcher, AutoEQProfileManager and UpdateManager source. This pass did not disable the Mac's network or claim a new end-to-end offline experiment.
- Retained the existing detailed attribution, separate README.upstream.md, requirements, installation and manual-update policy. Local Markdown links resolve.
- All **335 catalog keys** in all five translations pass completeness, placeholder and compiler-extracted Debug/Release coverage. Three permission prompts remain covered. No localization strings or language behavior changed; Preview 12's visual/restart review remains applicable.

## Installation, settings and package

- Signed universal Preview 14 replaces Preview 13 at `/Applications/FineTune Scroll.app`. The prior preview was archived; three generated duplicate app/installer copies were cleaned. Official FineTune was unchanged.
- First packaging attempt failed because codesign did not receive an expected timestamp for a bundled Sparkle installer component. A clean packaging retry with the same tested source succeeded; no signing protections were disabled.
- Binary source: clean commit `d4582ded3862be194731831bdb422dcc0a2d26b4`.
- App and DMG strict code signatures verified; both Intel and Apple Silicon architectures are present. macOS minimum remains 15.4; upstream automatic-update feed absent. Intentionally unnotarized.
- DMG SHA-256 matches its manifest: `16614602ba538ee64379668d0981a045a347f98e8a8fce25531f2182e7fa2955`.
- Full saved settings match the snapshot taken immediately before normal quit/replacement. No preference repair was needed. No automated volume changes were issued during this pass.
- Final diagnostics: one canonical installed instance, two event taps including one enabled scroll tap, and no new FineTune crash report since installation. Short inspection does not establish long-duration stability.

## Publication and remaining hardware scope

[Preview 14 publication review](GITHUB-PREVIEW14-REVIEW.md) and [release body](releases/preview-14.md) supersede Preview 13. Proposed tag `v1.9.1-scroll-preview.14` has not been created. Source, manifest, DMG, checksum, and release text remain local pending final approval. No pushes, uploads, hosted workflows, releases, or upstream submissions occurred.

The existing manual hardware matrix remains separate: HDMI, multiple physical displays, full-screen Zoom focus retention, all Dock positions/auto-hide/natural-scroll variants, permission revocation/regrant, sleep/wake/session switching, and installation on another Mac were not newly verified by this Settings/README change.
