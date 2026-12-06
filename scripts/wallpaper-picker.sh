#!/usr/bin/env bash

set -u

config_home=${XDG_CONFIG_HOME:-"$HOME/.config"}
wallpaper_dir=${WALLPAPER_DIR:-"$HOME/Pictures/Wallpapers"}
theme="$config_home/rofi/wallpaper-picker.rasi"
icons_dir="$config_home/rofi/wallpaper-picker-icons"
setter="$config_home/wayfire/scripts/set-wallpaper.sh"

notify_error() {
    command -v notify-send >/dev/null 2>&1 && notify-send "Wallpaper picker" "$1"
    printf '%s\n' "$1" >&2
}

[[ -d $wallpaper_dir ]] || {
    notify_error "Wallpaper directory not found"
    exit 1
}

command -v rofi >/dev/null 2>&1 || {
    notify_error "Rofi is not installed"
    exit 1
}

[[ -x $setter ]] || {
    notify_error "Wallpaper setter is unavailable"
    exit 1
}

wallpaper_dir=$(cd -- "$wallpaper_dir" && pwd -P) || exit 1
current_dir=$wallpaper_dir

while :; do
    entries=()
    if [[ $current_dir != "$wallpaper_dir" ]]; then
        parent_dir=${current_dir%/*}
        entries+=("${parent_dir:-/}")
    fi

    mapfile -d '' -t folders < <(
        find "$current_dir" -mindepth 1 -maxdepth 1 -type d -print0 | LC_ALL=C.UTF-8 sort -zf
    )
    mapfile -d '' -t wallpapers < <(
        find "$current_dir" -maxdepth 1 -type f \
            \( -iname '*.png' -o -iname '*.jpg' -o -iname '*.jpeg' -o -iname '*.webp' \) \
            -print0 | LC_ALL=C.UTF-8 sort -zf
    )
    entries+=("${folders[@]}" "${wallpapers[@]}")

    ((${#entries[@]})) || {
        notify_error "No folders or supported images found"
        exit 1
    }

    display_path=${current_dir//$'\n'/ }
    if ! choice=$(
        for index in "${!entries[@]}"; do
            entry=${entries[$index]}
            filename=${entry##*/}
            if [[ $current_dir != "$wallpaper_dir" && $index == 0 ]]; then
                label='..'
                icon="$icons_dir/go-up.svg"
            elif [[ -d $entry ]]; then
                label="$filename/"
                icon="$icons_dir/folder.svg"
            else
                label=${filename%.*}
                icon=$entry
            fi
            label=${label//$'\n'/ }
            if [[ -r $icon ]]; then
                printf '%s\0icon\x1f%s\n' "$label" "$icon"
            else
                printf '%s\n' "$label"
            fi
        done | rofi -dmenu -i -no-custom -no-sort -show-icons -format i \
            -p "Wallpaper: $display_path" -theme "$theme"
    ); then
        exit 0
    fi

    [[ $choice =~ ^[0-9]+$ ]] || exit 0
    ((choice < ${#entries[@]})) || exit 1
    selected=${entries[$choice]}
    if [[ -d $selected ]]; then
        current_dir=$selected
        continue
    fi

    exec "$setter" --file "$selected"
done
