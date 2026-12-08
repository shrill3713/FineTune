# Preview validation

Public publication is on hold pending the user's functionality confirmation. No release should imply that the unchecked hardware scenarios below passed.

## Automated and local checks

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
- [ ] Trackpad, continuous, horizontal, and momentum events do not change volume.
- [ ] Switching outputs follows the new default and never writes to a stale device.
- [ ] HDMI software volume changes audibly while playing browser/Zoom audio.
- [ ] Square indicator appears on the pointer's display above windowed and full-screen Zoom without focus changes.
- [ ] Permission denial/revocation fails open; granting permission and retry restore gestures.
- [ ] Both toggles off remove interception; settings survive relaunch.
- [ ] Sleep/wake and session switching restore interception without swallowing unrelated input.
- [ ] All five languages render without missing text or clipped settings/action labels.
- [ ] Signed DMG installs through macOS's documented Open Anyway flow on a separate tester machine.
- [ ] User explicitly confirms functionality before any fork source push or public download publication.

## Known limits

Only discrete mouse-wheel events are accepted. Devices reporting continuous scrolling are excluded. AX hit testing is sampled outside the event callback; uncertain, stale, or freshly moved pointer targets pass through. Hover briefly before the first scroll. DDC-backed volume changes follow upstream's asynchronous device handling. Native-speaker translation review and macOS 15.4 hardware testing remain separate validation work.

## Publication hold

No fork changes or binary assets have been pushed or uploaded. The checkout's push URL is disabled pending functionality approval. An unchanged public upstream fork was created during initial setup before the publication hold; GitHub rejects making a public fork private, and the current CLI token lacks repository-deletion permission. It contains only upstream history, not this implementation.
