# Keep FineTune Scroll independent of upstream updates

FineTune Scroll uses a distinct bundle identifier, settings directory, and URL scheme, and opens its own GitHub Releases page for manual downloads. The official Sparkle feed is disabled because an upstream update could replace the gesture-enabled fork. This preserves upstream attribution while letting users keep both installations; only one should process audio at a time.

Preview builds are Developer ID signed and intentionally unnotarized, matching the distribution approach chosen for this project. Installation instructions explain macOS's Privacy & Security → Open Anyway flow. Public source and binary publication remain on hold until the user confirms app functionality.
