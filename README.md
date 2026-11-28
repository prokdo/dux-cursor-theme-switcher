# Cursor Theme Switcher

[[🇬🇧 EN]](README.md) | [[🇷🇺 RU]](README_RU.md)

Use separate cursor themes for light and dark mode in Dux Modular Shell.

![Cursor Theme Switcher settings](screenshot.png)

## Installation

Requires Dux Shell 2.1 or later. To install manually, place this repository in `${XDG_CONFIG_HOME:-$HOME/.config}/dms/plugins/cursorThemeSwitcher` and restart Dux.

## Usage

In **Dux Settings → Plugins**, enable **Cursor Theme Switcher**, open its settings and choose an installed cursor theme for each mode.

- **Keep current cursor** leaves the cursor as it is when entering that mode. This is the default.
- **System Default** switches to your system cursor theme.

Set the cursor size in the regular Dux settings.

## XWayland

The plugin can also update the cursor used by XWayland apps such as Minecraft. This requires Python 3, libX11 and libXcursor. Some apps may need to be restarted.

## License

[MIT](LICENSE)
