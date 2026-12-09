# FineTune Scroll changes from official FineTune 1.9.0

Compared against upstream `main` (`2285279`) and tag `v1.9.0`; their app source and Xcode project are identical. This audit distinguishes removed functionality from separate preferences and added behavior.

## HUD and gesture diagnosis

The live settings window showed both gesture toggles on, an Accessibility warning, and no HUD Style row. macOS System Settings simultaneously showed FineTune Scroll's Accessibility switch on. The permission service relied on a distributed notification and could fail to refresh cached trust or reconcile event taps. A regression test reproduces a grant followed by app activation without that notification; it fails before the fix and passes after it. However, after fixing refresh and restarting, the live permission API still reported false despite the enabled system toggle. The notification fix alone did not resolve the live permission mismatch. System logs also showed unsigned Debug/test copies using the installed app's identifier; Debug now uses a distinct Development identifier and URL scheme, and test-host settings are isolated. Renewal of the installed app's OS permission entry and actual gesture acceptance remain pending.

The HUD selector inherited an upstream condition requiring both media-key control and cached Accessibility trust. It was hidden, not deleted. Live inspection of the installed build confirmed that the fix keeps Classic and Tahoe choices visible regardless of permission or whether media-key interception is enabled, and restores the existing Volume/Media Keys sections ahead of the added gesture section. Permission checks now refresh on app activation, after requesting access, and every second, without prompting during polling.

A throwaway NSHostingView unit-test attempt returned an empty accessibility tree and was discarded because it could not distinguish this UI regression. The actual installed app's accessibility tree is used to verify the visible selector instead.

## Removed or replaced

- Upstream Sparkle automatic checking, automatic downloading, update installation, and the update feed are disabled. Their automatic-update control and last-checked display were replaced with a manual link to this fork's GitHub Releases. This was explicitly planned to prevent an upstream binary replacing the fork.
- The original `finetune://` URL scheme is replaced by `finetune-scroll://` for the fork. The audit caught a regression: the handler still rejected the renamed scheme. A failing dispatch regression test caught this and the handler now accepts the schemes registered by its actual app bundle. Existing links targeting the original scheme still target the official app. Development uses `finetune-scroll-development://`.
- Running the official app and this fork simultaneously is refused to prevent competing audio processing. Both installations may remain on disk.

## Retained

- Both Classic and Tahoe HUDs, media-key handling, and configured global app-volume/mute shortcuts.
- Per-app volume, mute, boosts, routing and multi-output controls.
- EQ presets, custom presets, AutoEQ profile import/search, and loudness processing.
- Output/input selectors, device details, software volume for HDMI, hardware/DDC backends, priority, Bluetooth connections, input lock, system sounds, alert volume, and disconnect notifications.
- Appearance, icon style, popup size, launch-at-login and reset controls.

Most edits in these controls only replace visible English strings with localized resources. The media-key volume arithmetic was shared with the new gesture caller; audio processing algorithms were not removed.

## Separate saved state

The fork uses its own bundle ID and Application Support directory. Official FineTune's saved app volumes, routing, EQ settings, custom profiles, shortcuts, HUD preference, and other settings were not copied into the new directory. They remain in the official app's directory. In particular, the official configuration selects Classic while the fork initially selected the upstream default, Tahoe. This is a fresh configuration, not deletion of the saved original data.

## Added behavior

- Independent opt-in menu-bar and Dock gestures, accepting discrete wheel events only.
- Gesture volume changes follow the current macOS default output, using a fixed 5-point step and the selected HUD style on the pointer's display, including full-screen applications. As of Preview 7, Classic remains centered and Tahoe provides its interactive control near the menu bar; the original gesture-only Classic override was removed.
- Five complete app localization catalogs and localized accessibility/permission text.
- Separate aggregate-audio-device naming and cleanup, so fork startup does not destroy official FineTune's devices.
- Signed, unnotarized local DMG preparation. Public publication remains on hold.

## Preview 5: Dock access and renderer crash

The app now keeps a normal Dock icon. Launching or clicking that icon presents the existing FluidMenuBarExtra panel, independently of status-button visibility; the menu-bar icon, gear button, and Settings scene remain. Closing Settings or dismissing the panel does not terminate audio control.

Crash reports identified an actor-isolated computed volume binding read by SwiftUI's asynchronous renderer. A regression test reproduced the actor trap before the fix. Volume projections now capture the source binding in nonisolated conversions; other computed binding getters capture state bindings or current display values without capturing the actor-isolated View. UI action setters keep their existing behavior. Concurrency checks remain enabled.

## Preview 6: Dock placement near the menu bar

Dock launches and reopens now position the same volume panel at the top-right of the pointer display's usable frame, inset by 8 points. A window-specific move/resize observer preserves that anchor during content-size updates. Physical status-button clicks and the existing popup hotkey release the Dock anchor so FluidMenuBarExtra retains its normal icon-relative placement. Every Dock invocation selects the current pointer display again, including when the panel is already visible. Panel size is bounded to the usable frame on smaller displays.

## Preview 8: local Accessibility hit-test isolation

The newer crash report `FineTune-2026-12-09-114848.ips` preserves the original stack: `FineTuneScroll.bar-hit-test` → `AXUIElementCopyElementAtPosition` → this app's `NSHostingView.accessibilityHitTest` → the Tahoe slider binding → main-actor assertion. The gesture poller was using the system-wide AX object on a worker, allowing a query over FineTune's own HUD or popup to synchronously enter SwiftUI off the main thread. This also explains the earlier startup failure while the pointer was over the initial popup.

The detector now resolves the topmost owner using WindowServer metadata, scopes each AX query to its application, and routes this process's queries to the main actor. Foreign queries remain on the worker, outside the event-tap callback. If a system broker returns a local element, attribute traversal is retried on the main actor. Unknown targets fail open. Geometry chooses only the query recipient; AX roles still decide whether the pointer is over a visible bar or an open menu/panel. No actor checks were disabled and no HUD controls were removed.

## Preview 9: restore positional detection and reject non-bar scrolling

The user confirmed both HUD styles work, but Preview 8 introduced a detection regression: menu-bar scrolling changed volume over ordinary content, while Dock scrolling did nothing. App-scoped AX position queries were not equivalent to the original system-wide lookup; the window-owner routing did not reliably identify the surface under the pointer. Preview 8 was stopped immediately while correcting this.

Restored the system-wide position lookup on the main actor, outside the event-tap callback, with a short messaging timeout and failure backoff. The returned element's actual PID determines whether ancestry traversal runs locally or on the worker. A broker crossing back into this process resumes from the exact local element on main. This preserves the startup self-query fix without scoped-position or WindowServer ownership heuristics. Menu-bar/Dock candidates must additionally contain the pointer in their actual AX position/size bounds; missing or invalid bounds fail open. Mouse clicks and monitor shutdown invalidate pending hit generations so older results cannot reinstate a bar hit after opening a menu. HUD selection and volume arithmetic remain unchanged.

## Preview 10: Settings in the Dock menu

The Dock icon's native right-click menu now includes a localized Settings… item. It invokes the same SwiftUI Settings action used by the popup gear and ⌘,. A launch-time request is retained until the scene action is registered. Left-click/reopen still presents the existing volume popup. No gesture, volume, or HUD implementation changed.
