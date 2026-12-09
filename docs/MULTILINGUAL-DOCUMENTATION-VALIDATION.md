# Multilingual documentation validation — Preview 14

This internal engineering report is outside the public translation requirement.

- Scope: six complete fork READMEs and six canonical Preview 14 release notes. No app source, catalog strings, binaries, DMGs, source tags or release assets changed.
- All documents have matching section order, technical identifiers, URLs, numerical values and code/checksum blocks. Each translation records the complete English source SHA-256. The upstream Chinese README is archived separately.
- Every language includes the machine-assisted / awaiting human review notice. Wording and app terminology were reviewed during drafting; fluent-speaker review is still outstanding.
- Eleven documentation tests pass: complete fixture, missing language, empty content, stale English, untranslated section, altered technical identifier, changed link/number, altered checksum, unregistered release, committed snapshot and real pre-push rejection despite working-tree repairs, and complete ordered release rendering.
- The application catalog audit passes all 335 keys in five locales, including placeholders. CI retains compiler-extracted UI coverage after building.
- GitHub’s Markdown renderer produced five complete expandable translation sections with the required native labels and unchanged checksum. English remains visible first. Scrolling, language selection and restart behavior lead every changes list.
- Repository-local pre-push hook installed; global Git configuration unchanged. Publishing uses a clean committed revision and validates all registered translations before one release-body update. Direct publishing remains available; manual bypasses remain possible.
- Separate pre-existing app CI issue: GitHub run 48265497037 failed MenuBarPopupControllerTests/resizeAndSwitchPlacement(). The earlier local 792-test Preview 14 validation passed. This documentation work does not change the app or claim that hosted test failure is resolved.
