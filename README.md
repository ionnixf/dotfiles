# Dotfiles

Current desktop setup built around **Niri**, **Noctalia**, **KDE Plasma 6**, **Helix**, **Foot / Alacritty**, and a **Graphite** monochrome palette.

## Contents

- `niri/` — Niri compositor config (`config.kdl`, plus fallback `waybar.css` / `waybar.jsonc`)
- `umbriel/` — Umbriel compositor config (`config.toml`)
- `noctalia/` — Noctalia shell config (`config.toml`) and custom `Graphite.json` palette
- `kde/` — Plasma panel and wallpaper, KWin and Karousel settings, shortcuts, keyboard layouts, Dolphin settings, and a Konsole profile
- `helix/` — Helix editor config (`config.toml`, `languages.toml`, `CONFIGURATION.md`, `themes/noctalia.toml`)
- `foot/` — Foot terminal config (`foot.ini`)
- `alacritty/` — Alacritty terminal config (`alacritty.toml`)
- `scripts/` — Desktop helper scripts (including `volume.sh` used by Niri audio keybinds)
- `wallpapers/` — Wallpaper collection (`~/Pictures/Wallpapers`)

## Install

```bash
git clone git@github.com:ionnixf/dotfiles.git ~/Projects/dotfiles
cd ~/Projects/dotfiles
./install.sh
```

`install.sh` backs up any existing non-symlink targets with a `.bak.<timestamp>` suffix before creating symlinks.

### KDE Plasma 6

To install the KDE settings alongside the rest of the dotfiles, log out of Plasma first, then run:

```bash
./install.sh --kde
```

This copies the KDE files into `${XDG_CONFIG_HOME:-$HOME/.config}` and the Konsole profile and color scheme into `${XDG_DATA_HOME:-$HOME/.local/share}/konsole`. Existing files that would be replaced are backed up with a `.bak.<timestamp>` suffix. The copies are independent so changes made by Plasma do not modify the repository. Monitor settings are not included.

Install the [Karousel](https://github.com/peter-fajdiga/karousel) KWin script separately if you want scrollable tiling and its shortcuts.
