#!/bin/sh
# Lock after 5 minutes idle, turn displays off after 10, suspend after 25 on
# battery, and lock before suspend. niri turns the displays back on by itself.
lock='swaylock -f -F --indicator-idle-visible --indicator-radius 100 -i ~/.local/share/backgrounds/psyduck-wp.png'
exec swayidle -w \
    timeout 300 "$lock" \
    timeout 600 'niri msg action power-off-monitors' \
    timeout 1500 '[ "$(cat /sys/class/power_supply/ACAD/online)" = 0 ] && loginctl suspend' \
    before-sleep "$lock" \
    lock "$lock"
