#!/bin/sh
# Power menu. swayidle locks the screen before suspend.

# 1Password crashes if the desktop closes while it's still open, then shows a
# crash report at the next login. Quit it first, waiting up to 5 seconds.
quit_1password() {
    pid=$(pgrep -o -u "$(id -u)" -f '^/opt/1Password/1password( |$)') || return 0
    kill "$pid" 2>/dev/null || return 0
    tries=50
    while kill -0 "$pid" 2>/dev/null && [ "$tries" -gt 0 ]; do
        sleep 0.1
        tries=$((tries - 1))
    done
}

choice=$(printf '%s\n' '󰌾  Lock' '󰒲  Suspend' '󰍃  Log out' '󰜉  Restart' '󰐥  Shut down' |
    fuzzel --dmenu --lines 5 --width 20 --prompt '')
case $choice in
*Lock) loginctl lock-session ;;
*Suspend) loginctl suspend ;;
*"Log out") quit_1password; niri msg action quit --skip-confirmation ;;
*Restart) quit_1password; loginctl reboot ;;
*"Shut down") quit_1password; loginctl poweroff ;;
esac
