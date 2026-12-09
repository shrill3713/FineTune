# FineTune Scroll

A FineTune fork that adds mouse-wheel volume control over the macOS menu bar and Dock, with full app localization in English, Simplified Chinese, Traditional Chinese, Japanese, Korean, and Russian.

**Local preview under validation. No fork release is approved for public download yet.**

## What it does

Enable **Menu bar scrolling**, **Dock scrolling**, or both in **Settings → Shortcuts**. Both are off by default. Scroll upward with a discrete mouse wheel to raise the current output's volume by 5 percentage points; scroll downward to lower it. The gesture follows the selected macOS output, including FineTune's HDMI software-volume backend, and shows the selected HUD style on the pointer's display: Classic is a centered square, and Tahoe is an interactive volume control near the menu bar.

The gestures use visible bars, including icons. Reveal an auto-hidden bar first. Trackpads, continuous/smooth scrolling, momentum, horizontal scrolling, open menus, and Dock panels retain normal behavior. Uncertain bar detection leaves scrolling untouched; hovering briefly allows detection before the first scroll.

**Settings → General → Language** offers System Default, English, 简体中文, 繁體中文, 日本語, 한국어, and Русский. Changes are saved immediately and take effect after restarting; choose **Restart Now** or **Later**. Restarting briefly interrupts audio processing. A pending notice remains until relaunch. System Default clears the app-specific override and follows macOS’s preferred languages, with English fallback. The selector shares the preference used by **System Settings → General → Language & Region → Applications**. Resetting audio settings preserves language. Preview translations are machine-assisted and welcome fluent-speaker corrections.

## Requirements

- macOS **15.4 or later**.
- A mouse producing discrete scroll-wheel events. Some smooth-scrolling mice are excluded.
- Accessibility permission for bar gestures and media-key interception.
- Audio-recording permission for FineTune's per-app audio processing.

Quit the official FineTune before running this fork. Both apps can be installed, but they must not process audio simultaneously. The fork uses its own bundle ID, preferences, settings folder, and URL scheme (`finetune-scroll://`).

## Install a reviewed preview

1. Open the DMG and drag **FineTune Scroll.app** into **Applications**.
2. Eject the disk image and launch the installed app.
3. Builds are **Developer ID signed but not notarized by Apple**. If macOS blocks the app, dismiss the message, open **System Settings → Privacy & Security**, choose **Open Anyway** for FineTune Scroll, and confirm **Open**. Repeat for the DMG if macOS also blocks it.
4. Click the Dock icon to open the volume popover near the menu bar at the top-right of the pointer’s display. Its gear button or **⌘,** opens Settings. You can also right-click the Dock icon and choose **Settings…** directly. Dismissing the popover leaves the app running.
5. Enable the desired gestures in **Settings → Shortcuts**. Grant Accessibility access when requested; if needed, quit and reopen the app after granting permission.
6. For an HDMI output whose slider does not work, enable FineTune's software-volume control in that device's details.

Automatic updates are disabled. Once public distribution is approved, source and downloads will be hosted at [the fork repository](https://github.com/shrill3713/FineTune) and [GitHub Releases](https://github.com/shrill3713/FineTune/releases). The app's Downloads tab opens that releases page; it never installs an upstream FineTune update.

## Build and verify locally

```sh
xcodebuild -project FineTune.xcodeproj -scheme FineTune -configuration Debug CODE_SIGNING_ALLOWED=NO build
xcodebuild -project FineTune.xcodeproj -scheme FineTune -configuration Debug CODE_SIGNING_ALLOWED=NO -skip-testing:FineTuneUITests test
python3 scripts/check_localizations.py
python3 scripts/build_preview.py
python3 scripts/install_preview.py --launch
```

Packaging requires a Developer ID Application identity in the keychain. If more than one exists, set `SIGNING_IDENTITY` to its certificate hash. The default build includes Apple Silicon and Intel; `--arch arm64` builds only Apple Silicon. Packaging writes a signed DMG, checksum, and source manifest to `build/preview/` and performs **no upload**. Its temporary app copy is removed after packaging. For local tests, `install_preview.py` replaces the installed app at one fixed path, archives older previews and duplicate generated app copies as ZIPs in Trash, and verifies the signature before launch. Quit all FineTune processes before running it. Each preview has its build number in its app display name, About screen, and Settings title. It does not notarize.

The manually triggered GitHub workflow prepares a signed artifact using `APPLE_CERTIFICATE_BASE64`, `APPLE_CERTIFICATE_PASSWORD`, and `KEYCHAIN_PASSWORD` repository secrets. It does not publish a release. After functionality is approved, publish only a clean, tagged source revision matching the artifact's manifest, together with its DMG and checksum.

See [the upstream change audit](docs/UPSTREAM-CHANGE-AUDIT.md), [validation status](docs/VALIDATION.md), [terminology](GLOSSARY.md), and [the identity/update decision](docs/adr/0001-independent-fork.md).

## Attribution and license

Based on [FineTune by Ronit Singh and contributors](https://github.com/ronitsingh10/FineTune). FineTune's audio controls, EQ, routing, and indicator designs remain upstream work. This fork adds bar gestures, localization, and separate distribution identity. Licensed under [GPL-3.0](LICENSE); retain the original copyright and license notices. See the [upstream README](README.upstream.md) and existing third-party notices for upstream features and dependencies.
