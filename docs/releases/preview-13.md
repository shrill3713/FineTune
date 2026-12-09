# FineTune Scroll 1.9.1 — Preview 13

A prerelease of the FineTune fork with optional mouse-wheel volume gestures, five translations, and Dock access to the volume panel and Settings.

## Changes

- Keyboard fine tuning now defaults to **Extra-Fine (1.56%)**, an exact 1/64 slider step. This applies to media keys, configured app-volume shortcuts, and popup arrow-key volume control. Menu bar and Dock scrolling stay at **5 percentage points per detent**.
- New installations, missing legacy step settings, and settings resets use Extra-Fine. Existing explicitly saved choices are preserved. Choose another step in Settings → Shortcuts → Volume Step.
- The README now leads with fast Menu bar/Dock volume control, then explains keyboard fine tuning, Dock access, languages, and installation. The original FineTune README remains separately linked.
- Settings → General → Language now offers System Default, English, 简体中文, 繁體中文, 日本語, 한국어, and Русский. The selector shares macOS's app-specific language preference.
- Choose Restart Now or Later after changing language. The UI stays in its current language until relaunch, with a pending-change notice. Audio settings reset preserves language.
- Independent Menu bar and Dock scrolling controls adjust current-output volume by 5 percentage points per discrete wheel detent. Both are off by default. The selected Classic or Tahoe HUD is used.
- Click the Dock icon for the volume panel near the menu bar. Right-click it for Settings.
- Includes the prior bar-boundary, startup/HUD, permission-refresh, and event-tap teardown fixes.

## Installation

Requires macOS 15.4 or later. The universal DMG supports Apple Silicon and Intel Macs.

1. Quit the official FineTune and any older FineTune Scroll instance.
2. Open `FineTune-Scroll-1.9.1-preview.13-universal.dmg` and drag FineTune Scroll to Applications, replacing the previous preview.
3. The app is Developer ID signed and **not notarized by Apple**. If macOS blocks it, dismiss the message, open System Settings → Privacy & Security, choose Open Anyway for FineTune Scroll, and confirm Open. Repeat for the DMG if needed.
4. Enable gestures in Settings → Shortcuts and grant Accessibility access when requested. Audio capture also requires the app's normal recording permission.

Automatic updates are disabled. Download future versions manually from this fork's GitHub Releases. Do not run the official app and this fork together.

## Validation and known limitations

- 792 available non-UI tests pass, with zero failures. All 335 UI keys and three permission prompts pass five-language coverage/placeholder checks.
- All six language choices and System Default were exercised in Preview 12; language code and resources are unchanged in Preview 13. Selector, restart prompt, and pending layouts were inspected in each language during that review. Translations are machine-assisted; fluent-speaker corrections are welcome.
- Only discrete vertical mouse wheels are supported. Trackpads, continuous/smooth scrolling, momentum, and horizontal input are excluded. Reveal auto-hidden bars first. Uncertain or stale bar detection passes scrolling through; hover briefly before the first detent.
- Basic bar scrolling, ordinary-content pass-through, both HUDs with Zoom/multiple windows, and Dock actions were previously user-confirmed. The complete auto-hide/Dock-position/natural-scroll matrix, full-screen Zoom focus retention, multiple physical displays, HDMI audio, sleep/wake/session switching, permission revocation/regrant, and installation on a separate Mac remain unverified.
- Preview 13 native UI verification measured exactly 1.5625 percentage points from one popup Right-arrow press and restored the original volume with Left. Settings shows Extra-Fine, with the existing HUD and gesture preferences preserved.
- Current validation used one attached display and built-in speakers. This preview does not claim those outstanding hardware scenarios passed.

## Source and integrity

Based on FineTune by Ronit Singh and contributors, under GPL-3.0. This is an independent fork.

Proposed source tag: `v1.9.1-scroll-preview.13`

Exact binary source: `cdc750becd9d82831e8722d3b58b4d3dd1d8d952`

SHA-256 (`FineTune-Scroll-1.9.1-preview.13-universal.dmg`):

```text
29fdd803ec2e3c0951931e0a8563ad01d41b1ab637dbb028718cc812178c00d5
```
