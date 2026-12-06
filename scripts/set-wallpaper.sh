#!/bin/sh

config_home=${XDG_CONFIG_HOME:-"$HOME/.config"}
i3_state_file="$config_home/i3/wallpaper"
state_file="$config_home/wayfire/wallpaper"
wallpaper_dir=${WALLPAPER_DIR:-"$HOME/Pictures/Wallpapers"}

notify_error() {
    command -v notify-send >/dev/null 2>&1 && notify-send "Wallpaper" "$1"
    printf '%s\n' "$1" >&2
}

first_wallpaper() {
    [ -d "$wallpaper_dir" ] || return 1

    for candidate in "$wallpaper_dir"/*; do
        [ -r "$candidate" ] || continue
        case $candidate in
            *.png|*.PNG|*.jpg|*.JPG|*.jpeg|*.JPEG|*.webp|*.WEBP)
                printf '%s\n' "$candidate"
                return 0
                ;;
        esac
    done

    return 1
}

case ${1:-} in
    --restore)
        wallpaper=
        if [ -r "$state_file" ]; then
            IFS= read -r saved < "$state_file" || saved=
            [ -r "$saved" ] && wallpaper=$saved
        fi
        if [ -z "$wallpaper" ] && [ -r "$i3_state_file" ]; then
            IFS= read -r saved < "$i3_state_file" || saved=
            [ -r "$saved" ] && wallpaper=$saved
        fi
        if [ -z "$wallpaper" ]; then
            wallpaper=$(first_wallpaper) || {
                notify_error "No wallpaper is available in $wallpaper_dir"
                exit 1
            }
        fi
        ;;
    --file)
        [ "$#" -eq 2 ] || {
            printf 'Usage: %s --restore | --file IMAGE\n' "$0" >&2
            exit 2
        }
        wallpaper=$2
        ;;
    *)
        printf 'Usage: %s --restore | --file IMAGE\n' "$0" >&2
        exit 2
        ;;
esac

[ -r "$wallpaper" ] || {
    notify_error "Wallpaper is unavailable: $wallpaper"
    exit 1
}

command -v swaybg >/dev/null 2>&1 || {
    notify_error "swaybg is not installed"
    exit 1
}
pkill -u "$(id -u)" -x swaybg 2>/dev/null || true
swaybg -i "$wallpaper" -m fill &

# Persist wallpaper state for both wayfire and i3 sessions
for target in "$state_file" "$i3_state_file"; do
    mkdir -p "$(dirname -- "$target")"
    state_tmp="$target.tmp.$$"
    if (umask 077; printf '%s\n' "$wallpaper" > "$state_tmp") &&
       mv -f -- "$state_tmp" "$target"; then
        :
    else
        rm -f -- "$state_tmp"
    fi
done
