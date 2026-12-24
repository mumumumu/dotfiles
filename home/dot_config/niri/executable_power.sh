#!/bin/sh
# Power menu. swayidle locks the screen before suspend.
choice=$(printf '%s\n' '󰌾  Lock' '󰒲  Suspend' '󰍃  Log out' '󰜉  Restart' '󰐥  Shut down' |
    fuzzel --dmenu --lines 5 --width 20 --prompt '')
case $choice in
*Lock) loginctl lock-session ;;
*Suspend) loginctl suspend ;;
*"Log out") niri msg action quit --skip-confirmation ;;
*Restart) loginctl reboot ;;
*"Shut down") loginctl poweroff ;;
esac
