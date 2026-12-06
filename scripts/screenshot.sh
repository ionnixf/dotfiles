#!/bin/sh

screenshot_dir=${SCREENSHOT_DIR:-"$HOME/Pictures/Screenshots"}
timestamp=$(date '+%Y-%m-%d_%H-%M-%S')
output="$screenshot_dir/$timestamp.png"

notify_error() {
    command -v notify-send >/dev/null 2>&1 && notify-send "Screenshot" "$1"
    printf '%s\n' "$1" >&2
}

command -v grim >/dev/null 2>&1 || {
    notify_error "grim is not installed"
    exit 1
}

mkdir -p "$screenshot_dir" || {
    notify_error "Unable to create screenshot directory"
    exit 1
}

case ${1:-} in
    full)
        grim "$output"
        ;;
    selection)
        command -v slurp >/dev/null 2>&1 || {
            notify_error "slurp is not installed"
            exit 1
        }
        region=$(slurp 2>/dev/null) || exit 0
        [ -n "$region" ] || exit 0
        grim -g "$region" "$output"
        ;;
    *)
        printf 'Usage: %s full | selection\n' "$0" >&2
        exit 2
        ;;
esac

if [ "$?" -ne 0 ] || [ ! -s "$output" ]; then
    rm -f -- "$output"
    exit 1
fi

if command -v wl-copy >/dev/null 2>&1; then
    wl-copy -t image/png < "$output"
fi

command -v notify-send >/dev/null 2>&1 && \
    notify-send -a "Screenshot" -i "$output" "Screenshot saved" "Copied to clipboard and saved to $output"
