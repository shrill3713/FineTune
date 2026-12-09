# Preview 13 local validation — 2026-12-09

## Default and compatibility

Fresh AppSettings and missing-field JSON decoding now select Extra-Fine. SettingsManager reset uses that same default. The exact slider-domain increment is 1/64 (1.5625 percentage points), displayed as 1.56%. There is no migration overriding an explicitly saved step.

Tests verify all four saved step choices round-trip, fresh storage starts Extra-Fine, a saved Normal choice survives reopening, and reset persists Extra-Fine. Existing Normal-step arithmetic fixtures explicitly select Normal; a separate media-key action regression verifies the new fresh default and an explicit 5-point gesture override. The shortcut dispatch test verifies the 1/64 default through its real app-volume path. Popup arrow handling reads the same setting and was exercised in the installed app. Bar gesture implementation is unchanged.

## Full test suite

- **792 passed, zero failed, zero skipped, no runtime warnings**.
- Result: `/tmp/finetune-scroll-baseline/Logs/Test/Test-FineTune-2026.12.09_16-28-28-+0800.xcresult`.
- Full available non-UI suite; the empty FineTuneUITests target is excluded. Native UI checks were performed separately.
- Existing language, HUD, bar detection/input policy, event-tap cleanup, Dock Settings, popup geometry, and audio regressions remain passing.

## Translation and README review

- All **335 catalog keys** in all five translations pass completeness, placeholders, and compiler-extracted Debug and Release coverage. Three permission prompts remain covered.
- No UI strings, translations, or language-switching behavior changed. Preview 12's six-language visual/restart review remains the language evidence; it was not unnecessarily repeated.
- README leads with “The fastest way to adjust your Mac’s volume—scroll over the Menu bar or Dock.” It distinguishes fixed 5-point gestures from default 1.56% keyboard fine tuning, names the media-key/custom-shortcut setup, and preserves installation, language, permission, licensing, and manual-update details.
- Local Markdown links resolve. Unsupported Windows modifier shortcuts and unconditional silence/HDMI verification claims are absent. Volume feedback is described as following macOS preferences. README.upstream.md was unchanged and remains separately linked.

## Installed behavior and preserved preferences

- Signed universal Preview 13 replaces Preview 12 at `/Applications/FineTune Scroll.app`; older preview/duplicate app copies were archived. Official FineTune was not changed.
- Settings → Shortcuts displays **Extra-Fine (1.56%)**. It was already the user's saved choice, so no forced step migration was necessary on this Mac.
- One popup Right-arrow press changed the built-in speaker volume from `0.5707945823669434` to `0.5864195823669434`: exactly `0.015625`. Left returned it exactly to the starting value.
- Preserved the user's Tahoe HUD, Menu bar scrolling off, Dock scrolling on, media-key control on, system appearance, compact popup, and System Default language choice. Both HUD options remain visible, with no Accessibility warning.
- The pre-install JSON snapshot and post-replacement comparison found the new-app default volume at 70% before replacement and 42% afterward. Restored 70% through the Audio UI; no cause is inferred from this observation. The final full saved settings object equals the pre-install snapshot.
- Final diagnostics found one canonical instance and two event taps, including one enabled scroll tap. No new FineTune crash report appeared after installation. This is a short validation session, not a long-duration stability claim.
- Current output remained built-in speakers. Existing manual hardware limitations from Preview 12 remain: HDMI, multiple physical displays, full-screen Zoom focus retention, the complete Dock/auto-hide/natural-scroll matrix, permission revocation/regrant, sleep/wake/session switching, and installation on a separate Mac were not newly established by this pass.

## Package and publication review

- Binary source: clean commit `cdc750becd9d82831e8722d3b58b4d3dd1d8d952`.
- App and DMG strict signatures verified. Universal Intel/Apple Silicon architectures, macOS 15.4 minimum, and absence of an upstream update feed verified. Intentionally unnotarized.
- DMG SHA-256: `29fdd803ec2e3c0951931e0a8563ad01d41b1ab637dbb028718cc812178c00d5`.
- [Preview 13 publication review](GITHUB-PREVIEW13-REVIEW.md) and [release body](releases/preview-13.md) supersede the Preview 12 candidate. Proposed tag `v1.9.1-scroll-preview.13` is not created. The source manifest, checksum, DMG, and release body are prepared locally.
- All new commits must retain the generic author and committer identity. Both remote push URLs remain disabled; no source push, public tag, upload, hosted workflow, release, or upstream submission was performed.
