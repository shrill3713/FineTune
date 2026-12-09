<!-- doc-language: en -->

<!-- l10n:r00 -->
# FineTune Scroll

<!-- l10n:language-nav -->
[English](README.md) · [简体中文](README.zh-CN.md) · [繁體中文](README.zh-TW.md) · [日本語](README.ja.md) · [한국어](README.ko.md) · [Русский](README.ru.md)

<!-- l10n:r01 -->
**The fastest way to adjust your Mac’s volume—scroll over the Menu bar or Dock.**

<!-- l10n:r02 -->
A simple utility that lets you adjust volume with your mouse wheel, without opening a volume slider. Based on FineTune, with Menu bar and Dock gestures, keyboard fine tuning, and five app translations alongside English.

<!-- l10n:r03 -->
Built on the amazing **[FineTune v1.9.0](https://github.com/ronitsingh10/FineTune/tree/v1.9.0)** by Ronit Singh and contributors.

<!-- l10n:r04 -->
**Version 1.9.1** — [Download the signed universal DMG](https://github.com/shrill3713/FineTune/releases/tag/v1.9.1-scroll).

<!-- l10n:release-build -->
**Download build:** This release reuses the signed Preview 14 download unchanged. The app and installer retain their Preview 14 build labels; no rebuild was performed.

<!-- l10n:review-notice -->
**Translations are machine-assisted and await human review. Corrections from fluent speakers are welcome.**

<!-- l10n:r05 -->
## Functionality

<!-- l10n:r06 -->
With your cursor over the visible **Menu bar** or **Dock**, including its icons:

<!-- l10n:r07 -->
- **Scroll up:** Raise the current output’s volume by 5 percentage points.
- **Scroll down:** Lower the current output’s volume by 5 percentage points.
- **Choose your area:** Enable Menu bar scrolling, Dock scrolling, or both.
- **See the result:** Choose the centered Classic HUD or the interactive Tahoe control near the menu bar.

<!-- l10n:r08 -->
Enable the gestures in **Settings → Shortcuts** and grant Accessibility access when prompted. Both scrolling controls are off by default. The gestures follow the current macOS output through FineTune’s hardware, DDC, or software-volume handling.

<!-- l10n:r09 -->
Reveal auto-hidden bars first. Use a discrete mouse wheel; trackpads, continuous/smooth scrolling, momentum, and horizontal scrolling are excluded. Open menus and Dock panels keep their normal scrolling behavior. If bar detection is uncertain, scrolling passes through; hover briefly before the first scroll. Volume feedback follows the macOS **Play feedback when volume is changed** setting.

<!-- l10n:r10 -->
### Keyboard fine tuning

<!-- l10n:r11 -->
**Quick adjustments with the wheel; fine adjustments with the keyboard.**

<!-- l10n:r12 -->
Media keys, configured volume shortcuts, and the popup’s arrow-key controls use **Extra-Fine (1.56%) steps by default**. The exact step is 1/64 of the volume slider, or 1.5625 percentage points. Menu bar and Dock scrolling remain at 5 percentage points per detent.

<!-- l10n:r13 -->
Choose **Extra-Fine (1.56%)**, **Fine (3.13%)**, **Normal (6.25%)**, or **Coarse (12.5%)** under **Settings → Shortcuts → Volume Step**. Enable **Media Keys Control** to use the volume keys through FineTune, and record any custom volume shortcuts you want to use. Media keys adjust the current output; configured App Volume shortcuts adjust the targeted app. In the popup, use ↑/↓ to select a row and ←/→ to adjust its volume; Shift doubles the arrow-key step.

<!-- l10n:r14 -->
The Extra-Fine default applies to new installations, older settings with no saved step, and settings resets. Existing saved step choices are preserved. This setting does not change mouse-wheel increments over the bars.

<!-- l10n:r15 -->
### Dock access

<!-- l10n:r16 -->
- **Click the Dock icon:** Open individual app and device volume controls near the top-right Menu bar area.
- **Right-click the Dock icon → Settings…:** Open preferences directly, even when the Menu bar is crowded.
- **Open Settings from the volume panel:** Click the gear or press **⌘,**.

<!-- l10n:r17 -->
### Languages

<!-- l10n:r18 -->
**Settings → General → Language** offers System Default, English, 简体中文, 繁體中文, 日本語, 한국어, and Русский. Changes take effect after restarting; choose **Restart Now** or **Later**. Restarting briefly interrupts audio processing, and a pending notice remains until relaunch.

<!-- l10n:r19 -->
System Default follows macOS’s preferred languages, with English fallback. The selector shares macOS’s app-specific language preference. Resetting audio settings preserves language.

<!-- l10n:r20 -->
## Requirements

<!-- l10n:r21 -->
- macOS **15.4 or later**.
- A mouse producing discrete scroll-wheel events. Some smooth-scrolling mice are excluded.
- Accessibility permission for bar gestures and media-key interception.
- Audio-recording permission for FineTune's per-app audio processing.

<!-- l10n:platform-verification -->
**Platform verification:** The added features have been tested only on Apple Silicon (M-series) Macs. Intel functionality has not yet been verified. The download includes binaries for both architectures.

<!-- l10n:r22 -->
Quit the official FineTune before running this fork. Both apps can be installed, but they must not process audio simultaneously. The fork uses its own bundle ID, preferences, settings folder, and URL scheme (`finetune-scroll://`).

<!-- l10n:r23 -->
## Install a reviewed preview

<!-- l10n:r24 -->
1. Open the DMG and drag **FineTune Scroll.app** into **Applications**.
2. Eject the disk image and launch the installed app.
3. Builds are **Developer ID signed but not notarized by Apple**. If macOS blocks the app, dismiss the message, open **System Settings → Privacy & Security**, choose **Open Anyway** for FineTune Scroll, and confirm **Open**. Repeat for the DMG if macOS also blocks it.
4. Click the Dock icon to open the volume popover near the menu bar at the top-right of the pointer’s display. Its gear button or **⌘,** opens Settings. You can also right-click the Dock icon and choose **Settings…** directly. Dismissing the popover leaves the app running.
5. Enable the desired gestures in **Settings → Shortcuts**. Grant Accessibility access when requested; if needed, quit and reopen the app after granting permission.
6. For an HDMI output whose slider does not work, enable FineTune's software-volume control in that device's details.

<!-- l10n:r25 -->
Automatic updates are disabled. Source and versioned downloads are hosted at [the fork repository](https://github.com/shrill3713/FineTune) and [GitHub Releases](https://github.com/shrill3713/FineTune/releases). The app's Downloads tab opens that releases page; it never installs an upstream FineTune update.

<!-- l10n:r26 -->
## Internet and updates

<!-- l10n:r27 -->
Core volume control, Menu bar and Dock gestures, HUDs, keyboard shortcuts, translations, routing, and local EQ processing work **offline**.

<!-- l10n:r28 -->
AutoEQ uses the internet to download its headphone catalog and uncached profiles. It can fetch the catalog at startup when no cache exists, or refresh a cache older than seven days. Downloaded and imported profiles are stored locally for offline use.

<!-- l10n:r29 -->
**Settings → Updates → Open GitHub Releases** opens the fork’s manual download page. It does not compare versions, run automatic update checks, or install updates. Downloading releases and opening external project/support links require internet access.

<!-- l10n:r30 -->
## Build and verify locally

<!-- l10n:r31 -->
```sh
xcodebuild -project FineTune.xcodeproj -scheme FineTune -configuration Debug CODE_SIGNING_ALLOWED=NO build
xcodebuild -project FineTune.xcodeproj -scheme FineTune -configuration Debug CODE_SIGNING_ALLOWED=NO -skip-testing:FineTuneUITests test
python3 scripts/check_localizations.py
python3 scripts/check_docs_translations.py
python3 scripts/install_doc_hooks.py
python3 scripts/build_preview.py
python3 scripts/install_preview.py --launch
```

<!-- l10n:r32 -->
Packaging requires a Developer ID Application identity in the keychain. If more than one exists, set `SIGNING_IDENTITY` to its certificate hash. The default build includes Apple Silicon and Intel; `--arch arm64` builds only Apple Silicon. Packaging writes a signed DMG, checksum, and source manifest to `build/preview/` and performs **no upload**. Its temporary app copy is removed after packaging. For local tests, `install_preview.py` replaces the installed app at one fixed path, archives older previews and duplicate generated app copies as ZIPs in Trash, and verifies the signature before launch. Quit all FineTune processes before running it. Each preview has its build number in its app display name, About screen, and Settings title. It does not notarize.

<!-- l10n:r33 -->
The manually triggered GitHub workflow prepares a signed artifact using `APPLE_CERTIFICATE_BASE64`, `APPLE_CERTIFICATE_PASSWORD`, and `KEYCHAIN_PASSWORD` repository secrets. It does not publish a release. After functionality is approved, publish only a clean, tagged source revision matching the artifact's manifest, together with its DMG and checksum.

<!-- l10n:translation-policy -->
README and release-note changes must update English and all five translations together. Run `python3 scripts/check_docs_translations.py` before publishing. Install the local pre-push check with `python3 scripts/install_doc_hooks.py`; CI runs the same check. Render or publish release notes only through the validated documentation scripts. These checks detect missing or stale content; human language review is still required.

<!-- l10n:r34 -->
See [the upstream change audit](docs/UPSTREAM-CHANGE-AUDIT.md), [validation status](docs/VALIDATION.md), [terminology](GLOSSARY.md), and [the identity/update decision](docs/adr/0001-independent-fork.md).

<!-- l10n:r35 -->
## About this fork

<!-- l10n:r36 -->
Based on [FineTune by Ronit Singh and contributors](https://github.com/ronitsingh10/FineTune). FineTune's audio controls, EQ, routing, and indicator designs remain upstream work. This fork adds bar gestures, localization, and separate distribution identity. Licensed under [GPL-3.0](LICENSE); retain the original copyright and license notices. See the [upstream README](README.upstream.md) and existing third-party notices for upstream features and dependencies.
