# Dotfiles

Current desktop setup built around **Niri**, **Noctalia**, **Helix**, **Foot / Alacritty**, and a **Graphite** monochrome palette.

## Contents

- `niri/` — Niri compositor config (`config.kdl`, plus fallback `waybar.css` / `waybar.jsonc`)
- `umbriel/` — Umbriel compositor config (`config.toml`)
- `noctalia/` — Noctalia shell config (`config.toml`) and custom `Graphite.json` palette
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
