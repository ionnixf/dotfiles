#!/usr/bin/env bash
set -euo pipefail

DOTFILES_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
CONFIG_HOME="${XDG_CONFIG_HOME:-$HOME/.config}"
DATA_HOME="${XDG_DATA_HOME:-$HOME/.local/share}"
BACKUP_SUFFIX=".bak.$(date +%Y%m%d-%H%M%S)"

case "${1:-}" in
    '') install_kde=false ;;
    --kde) install_kde=true ;;
    -h|--help) printf 'Usage: %s [--kde]\n' "$0"; exit 0 ;;
    *) printf 'Usage: %s [--kde]\n' "$0" >&2; exit 2 ;;
esac

link_item() {
    local src="$1"
    local dst="$2"

    mkdir -p "$(dirname "$dst")"

    if [ -L "$dst" ]; then
        rm -f "$dst"
    elif [ -e "$dst" ]; then
        mv "$dst" "${dst}${BACKUP_SUFFIX}"
        printf 'Backed up %s -> %s%s\n' "$dst" "$dst" "$BACKUP_SUFFIX"
    fi

    ln -s "$src" "$dst"
    printf 'Linked %s -> %s\n' "$dst" "$src"
}

# KDE rewrites its config files, so install independent copies.
copy_item() {
    local src="$1"
    local dst="$2"

    mkdir -p "$(dirname "$dst")"

    if [ ! -L "$dst" ] && [ -f "$dst" ] && cmp -s "$src" "$dst"; then
        return
    fi
    if [ -L "$dst" ] || [ -e "$dst" ]; then
        mv -T --backup=numbered -- "$dst" "${dst}${BACKUP_SUFFIX}"
        printf 'Backed up %s -> %s%s\n' "$dst" "$dst" "$BACKUP_SUFFIX"
    fi

    cp -- "$src" "$dst"
    printf 'Copied %s -> %s\n' "$src" "$dst"
}

link_item "$DOTFILES_DIR/niri/config.kdl" "$CONFIG_HOME/niri/config.kdl"
link_item "$DOTFILES_DIR/niri/waybar.css" "$CONFIG_HOME/niri/waybar.css"
link_item "$DOTFILES_DIR/niri/waybar.jsonc" "$CONFIG_HOME/niri/waybar.jsonc"

link_item "$DOTFILES_DIR/umbriel/config.toml" "$CONFIG_HOME/umbriel/config.toml"

link_item "$DOTFILES_DIR/noctalia/config.toml" "$CONFIG_HOME/noctalia/config.toml"
link_item "$DOTFILES_DIR/noctalia/palettes/Graphite.json" "$CONFIG_HOME/noctalia/palettes/Graphite.json"

link_item "$DOTFILES_DIR/helix/config.toml" "$CONFIG_HOME/helix/config.toml"
link_item "$DOTFILES_DIR/helix/languages.toml" "$CONFIG_HOME/helix/languages.toml"
link_item "$DOTFILES_DIR/helix/CONFIGURATION.md" "$CONFIG_HOME/helix/CONFIGURATION.md"
link_item "$DOTFILES_DIR/helix/themes/noctalia.toml" "$CONFIG_HOME/helix/themes/noctalia.toml"

link_item "$DOTFILES_DIR/foot/foot.ini" "$CONFIG_HOME/foot/foot.ini"
link_item "$DOTFILES_DIR/alacritty/alacritty.toml" "$CONFIG_HOME/alacritty/alacritty.toml"

for script in "$DOTFILES_DIR/scripts/"*.sh; do
    [ -e "$script" ] || continue
    link_item "$script" "$CONFIG_HOME/wayfire/scripts/$(basename "$script")"
done

link_item "$DOTFILES_DIR/wallpapers" "$HOME/Pictures/Wallpapers"

if "$install_kde"; then
    for config in "$DOTFILES_DIR/kde/config/"*; do
        copy_item "$config" "$CONFIG_HOME/$(basename "$config")"
    done
    for asset in "$DOTFILES_DIR/kde/konsole/"*; do
        copy_item "$asset" "$DATA_HOME/konsole/$(basename "$asset")"
    done
fi

printf '\nDone!\n'
