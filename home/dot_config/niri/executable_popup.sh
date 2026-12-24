#!/bin/sh
# Open a terminal program in a small floating window, or close it if it's open.
# Usage: popup.sh NAME COMMAND [ARGS...]
name=$1; shift
id=$(niri msg -j windows | jq -r --arg a "popup.$name" 'first(.[] | select(.app_id == $a) | .id) // empty')
[ -n "$id" ] && exec niri msg action close-window --id "$id"
exec ghostty --class="popup.$name" --title="$name" --gtk-single-instance=false \
    --confirm-close-surface=false --window-width=110 --window-height=32 -e "$@"
