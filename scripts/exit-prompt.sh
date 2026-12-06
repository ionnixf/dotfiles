#!/bin/sh
choice=$(printf 'No\nYes\n' | rofi -dmenu -i -p 'Exit Wayfire?' -no-custom -no-sort -no-show-icons -theme-str 'window { width: 280px; } listview { lines: 2; }') || exit 0
[ "$choice" = Yes ] || exit 0
# Limit termination to this user's compositor, never the transient shell parent.
pkill -TERM -u "$(id -u)" -x wayfire
