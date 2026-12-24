#!/bin/sh
# Waybar module: how many Void updates are waiting, plus 1Password, which Void
# doesn't package. "updates.sh install" installs them, for use in a terminal.

if [ "$1" = install ]; then
    sudo xbps-install -Su
    [ -x ~/.local/bin/update-1password ] && { echo; ~/.local/bin/update-1password; }
    pkill -RTMIN+8 -x waybar
    printf '\nPress Enter to close. '
    read -r _
    exit
fi

# The network may still be coming up at login.
tries=10
until out=$(xbps-install -Mun 2>&1); do
    tries=$((tries - 1))
    if [ "$tries" -le 0 ]; then
        jq -cn --arg t "Couldn't check for updates:
$(echo "$out" | tail -n 3)" '{text: "?", tooltip: ($t | @html), class: "error"}'
        exit
    fi
    sleep 15
done

list=$(echo "$out" | awk '$2 == "update" {print $1}')
if [ -x ~/.local/bin/update-1password ]; then
    new=$(~/.local/bin/update-1password --check 2>/dev/null | grep -q '^Run ' && echo "1password (run update-1password)")
    list=$(printf '%s\n%s' "$list" "$new" | sed '/^$/d')
fi
[ -n "$list" ] || { echo '{"text": ""}'; exit; }
echo "$list" | jq -Rsc 'split("\n") | map(select(. != "")) |
    {text: (length | tostring),
     tooltip: ((.[:25] | join("\n")) + (if length > 25 then "\nand \(length - 25) more" else "" end) | @html)}'
