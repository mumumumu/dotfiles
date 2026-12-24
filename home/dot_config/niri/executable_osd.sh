#!/bin/sh
# Change the volume or brightness and show the new level with wob.
# Usage: osd.sh daemon | volume up|down|mute | brightness up|down
fifo=$XDG_RUNTIME_DIR/wob.fifo

# Opening read-write never blocks, even if wob isn't running.
show() { [ -p "$fifo" ] && echo "$*" 1<>"$fifo"; }

case "$1 $2" in
"daemon ")
    rm -f "$fifo"
    mkfifo -m 600 "$fifo" || exit 1
    exec wob 0<>"$fifo" ;;
"volume up") wpctl set-volume -l 1.2 @DEFAULT_AUDIO_SINK@ 5%+ ;;
"volume down") wpctl set-volume @DEFAULT_AUDIO_SINK@ 5%- ;;
"volume mute") wpctl set-mute @DEFAULT_AUDIO_SINK@ toggle ;;
"brightness up") brightnessctl -q set 10%+ ;;
"brightness down") brightnessctl -q --min-value=1 set 10%- ;;
*) echo "usage: osd.sh daemon | volume up|down|mute | brightness up|down" >&2; exit 2 ;;
esac

case $1 in
volume) show "$(wpctl get-volume @DEFAULT_AUDIO_SINK@ | awk '{printf "%.0f%s", $2 * 100, (/MUTED/ ? " muted" : "")}')" ;;
brightness) show "$(brightnessctl -m | cut -d, -f4 | tr -d %)" brightness ;;
esac
