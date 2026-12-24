#!/bin/sh
# Edit the last screenshot, which niri leaves on the clipboard.
if ! wl-paste --list-types 2>/dev/null | grep -qx image/png; then
    exec notify-send -a Screenshot "No screenshot on the clipboard" "Take one with Super+Shift+S or Print first."
fi
wl-paste --type image/png | satty --filename -
