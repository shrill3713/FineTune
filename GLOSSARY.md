# FineTune Scroll

FineTune Scroll controls audio output and per-app volume, with optional mouse-wheel gestures over macOS bars.

## Language

**Current output**:
The audio device currently selected as the macOS default output. It can change while FineTune Scroll is running.
_Avoid_: selected app, fixed output

**Menu bar**:
The macOS bar containing application menus and status icons.
_Avoid_: navigation bar, nav bar

**Dock**:
The visible macOS application launcher, including its icons and background.

**Bar gesture**:
A discrete mouse-wheel scroll over an enabled, visible **Menu bar** or **Dock** that adjusts the **Current output** volume.

**Volume indicator**:
The temporary display showing the resulting volume after a **Bar gesture**, using the selected Classic square or interactive Tahoe control.
_Avoid_: permanent panel, popover

**Preview**:
A signed, unnotarized build used to confirm functionality before public distribution.

**App language**:
The language used by the app's interface and accessibility text after launch.

**System Default**:
The **App language** choice that follows macOS's preferred languages without an app-specific override.

**Pending language change**:
A saved **App language** preference that will take effect after the app restarts.
