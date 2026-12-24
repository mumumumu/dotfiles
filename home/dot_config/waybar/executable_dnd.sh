#!/bin/sh
# Waybar module for do not disturb. "dnd.sh toggle" switches it.
if [ "$1" = toggle ]; then
    makoctl mode -t do-not-disturb >/dev/null
    pkill -RTMIN+9 -x waybar
elif makoctl mode | grep -qx do-not-disturb; then
    echo '{"alt": "on", "tooltip": "Do not disturb: only urgent notifications are shown"}'
else
    echo '{"alt": "off", "tooltip": "Notifications are on"}'
fi
