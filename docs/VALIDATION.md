# Preview validation

[FineTune Scroll 1.9.2](https://github.com/shrill3713/FineTune/releases/tag/v1.9.2-scroll) is the current release. Its universal DMG passed the signature and privacy audits, and all 799 non-UI tests passed. The user confirmed that 1.9.2 launched and that scrolling worked after removing and re-adding the app in Accessibility. The earlier release downloads were removed from GitHub. The older records below describe past builds and their outstanding hardware checks.

## macOS build privacy policy

All macOS builds, including Debug and Release, must exclude developer-identifying information and build-machine paths. Apply this to the app, nested code, DMG contents, bundled files, metadata, debug information, and app diagnostics. Exclude personal signing identities, developer account and team identifiers, build-machine usernames, and absolute source, Xcode project, or build output paths. Keep provenance, symbols, and build logs in private records outside the app and DMG.

The DMG is the sole installer for new macOS releases, previews, and test downloads. Use ad hoc signing for the DMG, the app, and any nested code. Inspect the finished download for developer identity and build paths. Verify first launch on a separate Mac using Apple's per-app **Open Anyway** flow where permitted. Check that settings survive replacement and that Accessibility access and audio controls work after installation.

`python3 scripts/build_preview.py` and the GitHub preview workflow build and verify the ad hoc signed DMG without a signing certificate. The validation records below describe earlier builds and their original signing.

The handle-free app identity continues to read the existing FineTune Scroll settings file. On first launch, it imports the previous macOS preference domain and restores the saved launch-at-login choice. macOS may ask for Accessibility and protected audio access again. The **Open GitHub Releases** action resolves the public project by repository ID when clicked. GitHub's page still displays the account that owns the repository.

At each preview handoff, confirm the mounted DMG and all architectures passed the privacy and ad hoc signature checks. Check the release notes and outgoing Git metadata for the configured private email fingerprint. Keep the build manifest, symbol files, test results, and local logs in private build records. The release download assets are the DMG and its checksum.

The Xcode app target rejects leaked paths before signing. CI also verifies the signed Debug app. For local Debug builds, use the same compiler settings. Optimizing the Swift packages keeps their debug-only source paths out of the app while preserving the Debug configuration.

```sh
xcodebuild build -project FineTune.xcodeproj -scheme FineTune \
  -configuration Debug -destination 'generic/platform=macOS' \
  -derivedDataPath build/DerivedData ENABLE_CODE_COVERAGE=NO \
  SWIFT_UPCOMING_FEATURE_CONCISE_MAGIC_FILE=YES SWIFT_OPTIMIZATION_LEVEL=-O
python3 scripts/macos_privacy.py build/DerivedData/Build/Products/Debug/FineTune.app \
  --build-path "$PWD"
```

## Preview 14 acceptance snapshot — 2026-12-09

Signed, intentionally unnotarized **Preview 14** is installed locally. The duplicate Settings command is fixed: native inspection confirms one entry, including after a controlled cold relaunch. The menu, Command-comma and popup gear open the real Settings window; Dock-action regressions pass. The README credits FineTune v1.9.0 near the top and explains offline functionality and manual downloads. Full available non-UI suite: **792 passed**. All **335 catalog keys** plus three permission prompts pass five-language coverage and placeholder audits. See [Preview 14 validation](LOCAL-VALIDATION-PREVIEW14.md).

Extra-Fine keyboard defaults, fixed 5-point bar gestures, and prior language/HUD behavior are retained. Saved settings match the pre-install snapshot. [Preview 14 GitHub review](GITHUB-PREVIEW14-REVIEW.md) and release assets are prepared locally; the user approved publication on 2026-12-09 after testing the final DMG. Broader hardware scenarios below remain distinct. This report records local validation before publication. See [the Preview 14 source tag](https://github.com/shrill3713/FineTune/tree/v1.9.1-scroll-preview.14). No upstream contributions were prepared.

## Initial automated and local checks (historical)

- Baseline: unmodified upstream built successfully with Xcode 27.2 on macOS 26.7.3.
- Follow-up debug build and full non-UI suite: **763 tests passed, zero failures**.
- Five-language catalog and compiler-extracted UI coverage audit: **322 translated keys**, placeholder checks passed.
- Dedicated tests cover rejected scroll inputs, natural-scroll inversion, acceleration normalization, opt-in settings migration, shared software/hardware volume actions, mute semantics, and the square HUD bypassing full-screen suppression on a secondary display.
- Universal Release build: Apple Silicon (`arm64`) and Intel (`x86_64`) binaries built successfully.
- App and DMG: Developer ID signatures verified; app hardened runtime enabled; disk-image checksum verified. Intentionally unnotarized.
- Packaged metadata: separate bundle identity, macOS 15.4 minimum, upstream update feed absent, all five compiled language resources present.
- Native UI inspection could not connect to the menu-bar agent through the available computer-use interface. Layout and live gesture checks remain pending; a no-audio test-host launch was stopped afterward.
- Hardware acceptance below remains pending. Automated tests do not establish HDMI/Zoom or real Dock/menu-bar AX behavior.

## Functionality acceptance checklist

- [ ] Menu-bar gesture works over menus, status icons, and background on every attached display.
- [ ] Dock gesture works over icons and background with bottom, left, and right positioning.
- [ ] Auto-hidden bars require reveal; hidden edges retain normal scrolling.
- [ ] Open menus, Dock stacks/panels/previews, and ordinary application content retain scrolling.
- [ ] Mouse-wheel steps are 5 percentage points, independent of natural scrolling and acceleration.
- [ ] Vertical two-finger swipes adjust volume smoothly on both bars, including from zero. Lifting fingers stops adjustment. Horizontal and momentum events do not change volume.
- [ ] Switching outputs follows the new default and never writes to a stale device.
- [ ] HDMI software volume changes audibly while playing browser/Zoom audio.
- [ ] Square indicator appears on the pointer's display above windowed and full-screen Zoom without focus changes.
- [ ] Permission denial/revocation fails open; granting permission and retry restore gestures.
- [x] Both toggles off remove interception; settings survive relaunch (Preview 11 live registry and repeated launches).
- [ ] Sleep/wake and session switching restore interception without swallowing unrelated input.
- [ ] All five languages render without missing text or clipped settings/action labels.
- [ ] Signed DMG installs through macOS's documented Open Anyway flow on a separate tester machine.
- [x] User explicitly confirmed functionality and approved Preview 14 publication on 2026-12-09.

## Known limits

AX hit testing is sampled outside the event callback; uncertain, stale, or freshly moved pointer targets pass through. Hover briefly before the first scroll. DDC-backed volume changes follow upstream's asynchronous device handling. Native-speaker translation review and macOS 15.4 hardware testing remain separate validation work.

## Initial publication hold (historical)

This section records the initial hold, superseded by the approved public Preview 14 release.

No fork changes or binary assets have been pushed or uploaded. The checkout's push URL is disabled pending functionality approval. An unchanged public upstream fork was created during initial setup before the publication hold; GitHub rejects making a public fork private, and the current CLI token lacks repository-deletion permission. It contains only upstream history, not this implementation.

## Follow-up: permission and HUD regression

- Reproduced the live HUD row missing with gesture toggles on and an Accessibility warning.
- Confirmed macOS's FineTune Scroll Accessibility switch was on; the app still reported untrusted after a restart. Refresh alone did not resolve the OS permission mismatch.
- The permission service now checks on activation, after requesting access, and periodically. Regression tests cover activation without the distributed notification and grants while the menu-bar app remains inactive.
- Verified in the installed build that both Classic and Tahoe buttons remain visible even while the app reports untrusted.
- Development/test builds now have a separate bundle identity and URL scheme; test-host settings use a temporary directory.
- Auditing found and fixed a fork URL-scheme dispatch regression, covered by a test that failed before the fix.
- All functionality and publication gates remain in force. No source push or binary upload was performed.

Build 3 follow-up verification: the full non-UI suite passed **766 tests**, including the two permission-refresh regressions and URL dispatch. All 322 keys still pass five-language coverage and placeholder checks. The signed universal build 3 was installed locally. The live OS-permission mismatch remained after restarting; the user was asked to renew only the installed app's Accessibility entry before gesture acceptance testing. No effective-permission or live-gesture success is claimed yet.

## Preview 4: unambiguous local installation

- Installed display name: **FineTune Scroll — Preview 4**, version 1.9.1/build 4.
- Canonical installed path remains `/Applications/FineTune Scroll.app`; bundle identity and preference directory remain stable.
- About and Settings identify the build. Development display names are distinct from signed previews.
- Installer verifies the DMG checksum, exact fork identity, build metadata, and code signature before replacing the old installation. The previous installed copy is moved to Trash before the new copy takes its fixed path.
- Removed six duplicate generated app/test-runner/old-DMG copies to Trash; official FineTune 1.9.0 was not modified. Future packaging uses disposable staging and removes the raw release app copy afterward.
- Signed universal preview 4 installed and launched successfully. This cleanup does not claim that the unresolved OS Accessibility mismatch or live gestures passed.

## Preview 4 live permission check

- Removed the obsolete disabled Accessibility entry after the user completed macOS authentication.
- The permission picker initially resolved the old build 3 app in Trash. Archived that exact old copy as a ZIP and removed the selectable app bundle; the picker then selected `/Applications/FineTune Scroll.app`.
- After explicit user approval, added the installed app. macOS showed its Accessibility switch on and the live Preview 4 process logged an Accessibility trust refresh followed by `Media key tap installed`, establishing effective access.
- Measured current output through CoreAudio: MacBook Pro Speakers, approximately 30% hardware volume before gesture testing.
- Automated menu-bar scroll actions did not change the measured volume; their raw input classification was not established. The current HID inventory showed only the internal trackpad, which Preview 4 intentionally excludes. Physical mouse-wheel acceptance tests remain pending.
- Installer follow-up: obsolete app backups are now verified ZIP archives in Trash instead of selectable app bundles. A temporary fixture check verified archive payload preservation and refusal to archive the official FineTune identity.

## Preview 5: Dock access and crash regression

- Installed **FineTune Scroll — Preview 5**, version 1.9.1/build 5, at the canonical Applications path. Previous preview was replaced and archived; generated app copies and old installers were cleaned. Official FineTune remains unchanged.
- Release manifest records clean source `cd0efb40f73d67c23dc74dc266e63f096aa940d7`. Universal app and DMG signatures and disk-image checksum verified. No publication performed.
- Reproduced the crash with asynchronous reads of the same computed-binding pattern used by the device percentage control. The failing test generated the same `_dispatch_assert_queue_fail` / Swift actor-isolation trap as the live report. After making getter conversions nonisolated and capturing source bindings/display values, both regressions pass. Full non-UI suite: **769 passed, zero failed**. All 322 localization keys and extracted coverage checks pass.
- App metadata now enables a normal Dock icon. Launch/reopen delegates present the existing FluidMenuBarExtra panel without needing a visible status button. A test verifies presenting, repeated presenting, dismissing, and reopening the same panel.
- Installed-app inspection verified the popover at launch, gear-to-Settings, Audio and Shortcuts tabs, visible Classic/Tahoe choices, both saved gesture toggles enabled, and no Accessibility warning. The keyboard shortcut ⌘, opens Settings. Reopening via the app in Applications restored the popover after dismissal and with Settings already open.
- One canonical installed instance remained running through these checks (more than 90 seconds); no new crash reports appeared after installation. The computer-use interface cannot inspect the Dock's windowless native surface, so a direct physical Dock-icon click remains a user check; the same application-reopen route was exercised through Applications.
- Physical wheel, HDMI, full-screen Zoom, multi-display and language-layout acceptance gates remain pending. These checks do not establish all gesture functionality.

## Preview 6: Dock popover near the menu bar

- Installed signed universal **FineTune Scroll — Preview 6**, version 1.9.1/build 6, replacing Preview 5 at `/Applications/FineTune Scroll.app`. Installer archived the old preview and removed three generated app/old-installer copies. Official FineTune was unchanged.
- Clean source for the binary: `0f5ad48a536c5ba27da0a227bff49fdd5cd3cfd2`. App/DMG signatures and DMG checksum verified; intentionally unnotarized. No source or binaries published.
- Targeted popup-controller and asynchronous-binding suites passed: **11 tests, zero failures**. Coverage includes top/right 8-point insets, display frames with negative/stacked origins, oversized panels, reopening while visible, content resize, releasing the Dock anchor, and returning to Dock placement. AppKit constrains real windows to physically attached screens, so offset display cases use the pure geometry seam; live physical multi-display placement remains a hardware acceptance check. All 322 localization keys pass.
- Installed UI showed the volume panel, device levels, gear-to-Settings access and the build 6 Settings title. Both HUD choices and both previously enabled gesture toggles remained available, without an Accessibility warning. Closing Settings returned to the panel. One installed instance remained running, with no new crash reports during this inspection.
- Direct Dock/status-icon clicks and exact live screen coordinates cannot be inspected through the available window-only computer-use interface. Anchor switching and resizing were validated at the native window/geometry seams; user confirmation of final placement is still required.

## User confirmation and Preview 7 HUD selection

- The user confirmed Preview 6's Dock placement looks good, and both Dock and menu-bar wheel scrolling work and display the centered indicator. This establishes basic gesture operation; the full hardware matrix above remains separate.
- The user requested that gestures honor the selected HUD style. The initial implementation explicitly forced Classic to satisfy the original square-indicator requirement. A regression selecting Tahoe failed before the fix: expected 300×72, received the 200×200 Classic panel.
- Removed that style override. Classic remains a centered, click-through square. Tahoe uses the existing interactive slider/hover control at the pointer display's top-right usable edge, including over full-screen applications. Selection changes apply at the next event. Both styles still suppress duplicate feedback while the main popover is visible.
- Targeted HUD, style-persistence, binding-crash, and popup-controller checks passed: **38 tests, zero failures**. Tests cover both styles, mouse-event handling, immediate style switching, the pointer display's distinct full/usable frames, full-screen bypass, and popup suppression. All 322 translated keys still pass coverage/placeholder validation. Live Preview 7 gesture/control acceptance remains pending installation and user testing.

### Preview 7 local installation

- Signed universal Preview 7 installed at the canonical Applications path, replacing Preview 6; the installer archived the old app and cleaned three generated app/old-DMG copies. Signature and DMG checksum verified. Binary source is clean commit `8bb561dbaf8efd430f31752b4c0d6dc3b5a6653c`. No publication performed.
- Preserved saved Tahoe selection and both enabled gesture toggles. Live Settings inspection showed both HUD choices without an Accessibility warning. Individual device/app controls remain visible. Dismissed the main popover with Escape to allow gesture HUD testing.
- One first-launch crash occurred during the computer-use Accessibility query, before live gesture verification: `FineTune-2026-12-09-080020.ips`, build 7, SIGTRAP. Unified logs reported an ObservedObject background-update warning and main-queue assertion. CrashGuard's re-raised signal report does not identify the original caller, so no root cause or fix is claimed for this separate stability issue.
- Relaunched Preview 7 passed repeated UI inspection and stayed running for more than two minutes without another crash report or repeated assertion in its logs. The full-screen/hardware gesture matrix and live Tahoe gesture/control confirmation remain pending.

## Preview 8: startup crash fix

- The user reconfirmed that Dock/menu-bar wheel input adjusts volume. Preserve the existing volume-action and input-policy paths.
- The later report `FineTune-2026-12-09-114848.ips` contains the original failing stack, identifying a self-query from the bar detector's worker into `NSHostingView.accessibilityHitTest` and Tahoe's slider binding. The earlier SwiftUI observed-object warning was a symptom of off-main self-introspection, not evidence requiring removal of the update manager.
- A regression test preserving the old worker-dispatch behavior failed: `BarHitTestingTests/selfQueriesUseMainThread()` expected main-thread execution but received worker execution. After routing local queries to the main actor, it passes; foreign queries still run off-main. Additional cases cover topmost/transparent windows, negative display coordinates, unknown-target pass-through, and WindowServer menu-bar backgrounds routing to the foreground app.
- Full non-UI test suite: **780 passed, zero failed**. Both HUD styles, interactive/click-through behavior, immediate style changes, pointer-display placement, full-screen bypass, popup suppression, scroll-input policies, and previous binding regressions remain covered. All 322 translated keys pass validation.
- The temporary startup stress harness and its test settings were isolated from the installed configuration; its source changes were removed. No public source push, release, or upload was performed. Live installed-build acceptance follows below.

### Preview 8 installation and live startup checks

- Installed signed universal **FineTune Scroll — Preview 8**, version 1.9.1/build 8, replacing Preview 7 at `/Applications/FineTune Scroll.app`. The previous app was archived and three generated app/old-installer copies were removed. Official FineTune was not modified.
- Binary source: clean commit `d60008a93a848a3da1f9a805449e500949ff491f`. Developer ID signatures, hardened runtime packaging, and DMG checksum verified. Intentionally unnotarized; no publication performed.
- Three cold launches were inspected through the native UI. Pointer-over-popup clicks, output/input view switching, gear-to-Settings, and the Shortcuts tab worked with the detector enabled. No new crash reports or ObservedObject/main-queue assertion warnings appeared after installation during these checks. The current installed process was left running.
- Both gesture toggles, saved Tahoe style, and effective Accessibility access were preserved. Both HUD choices remain visible. The 780-test suite covers both actual HUD panel styles, interactivity, frame placement, style switching, full-screen behavior, and popup suppression.
- Native automation rejected the media-volume key name and cannot establish discrete-wheel input. A physical test of Tahoe and Classic was requested from the user; live wheel/HUD confirmation for Preview 8 remains pending. The current foreground UI was left alone after the tool detected user interaction. No live wheel success or full-screen Zoom acceptance is inferred from unit tests.

## Preview 9: bar-only scrolling correction

- User confirmed both HUD styles worked in Preview 8, but reported that Menu bar scrolling affected the entire screen and Dock scrolling did nothing. Stopped Preview 8 during repair. This invalidates Preview 8's gesture acceptance, despite its startup checks passing.
- New failing regressions reproduced the missing bar-bounds constraint and required main-thread position resolution. They fail before the correction and pass afterward. Fixtures cover bottom/left/right Dock bounds, menu-bar bounds, ordinary content, secondary-display coordinates, and missing/non-finite geometry.
- Removed app-scoped positional lookup and CG window-owner routing. Restored true system-wide positional resolution on main, leaving foreign ancestry traversal on the worker and retrying local ancestry only on main. Added real AX frame containment and generation invalidation for stale asynchronous results.
- Targeted hit-testing, scroll policy and HUD checks passed. Full-suite results and installed-build verification follow below. No publication performed.

### Preview 9 installation

- Full non-UI suite passed: **780 tests, zero failures**. All 322 translation keys still pass coverage/placeholder validation.
- Installed signed universal **FineTune Scroll — Preview 9**, version 1.9.1/build 9, replacing Preview 8 at the canonical Applications path. Archived the previous app and cleaned three generated app/old-DMG copies; official FineTune was unchanged. Binary source is clean commit `83529351a40860fa05ca4331d2796a967d0b217c`. Signature and DMG checksum verified; intentionally unnotarized. Nothing published.
- Native inspection showed the Preview 9 volume panel, then exercised a pointer-over-header hit and dismissed the popup with Escape. One installed instance remained running with no new crash report during inspection. The installed app's real physical-wheel tests of Menu bar, Dock, and ordinary page content were requested from the user; no pass is inferred until confirmed.

### Preview 9 user acceptance — 2026-12-09

The user confirmed that Menu bar and Dock scrolling both adjust volume, and scrolling elsewhere no longer changes volume. This confirms the installed Preview 9 bar-boundary correction. Other hardware/layout scenarios in the acceptance checklist remain separate checks. The user explicitly requested that commits and builds remain local; the publication hold remains in effect.

The user additionally tested Zoom and multiple windows and confirmed that both HUD styles always appeared. This records successful HUD visibility in those tested conditions. Full-screen mode, multiple displays, and focus retention were not explicitly specified in this report, so their distinct checklist items remain pending.

## Preview 10: direct Dock Settings access

Added a localized Settings… item to the native Dock menu. Tests invoke its real NSMenu action and verify that it opens Settings without opening the volume popup, that left-click reopen remains routed to the popup, and that a cold request completes exactly once when SwiftUI supplies the Settings action. Targeted Dock-menu, popup, and bar-hit tests passed; all 322 translation keys pass coverage/placeholder checks. No gesture or HUD implementation changed. Local packaging and installation follow below.

### Preview 10 installation

- **16 targeted tests passed**, including native Dock-menu action dispatch, launch-time Settings requests, popup reopening, and bar-hit isolation/containment. Translation checks pass for all 322 keys.
- Signed universal Preview 10 installed at the canonical Applications path, replacing Preview 9 and removing three generated app/old-installer copies. Initial packaging encountered a missing signing timestamp; a clean retry succeeded. App/DMG signatures and checksum verified. Binary source is clean commit `f2b1bbe84dcf727b30141da4a6e5a8a21f18cc72`. No publication performed.
- Live UI inspection verified startup and the existing Settings scene through ⌘,, with the build 10 title. Closed Settings and dismissed the popup; one installed instance remained running with no new crash report during inspection. The shared scene action is the one registered for the Dock menu; direct physical right-click dispatch remains a user UI check because the available native tool cannot address the windowless Dock surface.

## Preview 11: local full-suite and translation review

See [Local validation — 2026-12-09](LOCAL-VALIDATION-2026-12-09.md). Corrected two dynamic localization gaps, refined Chinese/Russian wording, and explicitly invalidated gesture/media-key event-tap resources on teardown. Full suite: **783 passed, zero failures**. Signed universal Preview 11 replaced Preview 10 locally; signature and checksum verified. All five locale Settings layouts were inspected, then normal English launch restored. No source push, tag, upload, workflow run, or release was performed.

## Preview 12: app language selector

Added the macOS-backed language module, native-name picker, deferred restart/pending flow, and safe relaunch helper. Language survives audio reset; external preferences are refreshed without duplicating settings. Final full suite: **790 passed**. All **335 keys** pass localization/extraction checks. Signed universal Preview 12 is installed, normal English/System Default restored, and final signature/checksum verified. See [the detailed report](LOCAL-VALIDATION-PREVIEW12.md) and [publication review](GITHUB-PREVIEW12-REVIEW.md). Nothing published.

## Preview 13: keyboard fine tuning and README

Changed fresh/missing/reset step defaults to Extra-Fine, preserving explicit saved choices. Expanded compatibility/action tests; full suite **792 passed**. The README highlights quick 5-point bar scrolling and fine 1.56% keyboard adjustments, with the original README separately linked. Signed universal Preview 13 is installed and native popup arrow increments verified. See [validation](LOCAL-VALIDATION-PREVIEW13.md) and [current release review](GITHUB-PREVIEW13-REVIEW.md). Nothing published.

## Preview 14: single Settings command and upstream credit

Suppressed commands from the popup library’s placeholder Settings scene while retaining the app’s real settings scene. Native inspection verifies one Settings entry before and after relaunch, with menu, shortcut and gear access intact. Added the requested upstream credit and Internet/updates explanation. Full suite **792 passed**; signatures, checksum and saved preferences verified. See [validation](LOCAL-VALIDATION-PREVIEW14.md) and [current publication review](GITHUB-PREVIEW14-REVIEW.md). Nothing published.
