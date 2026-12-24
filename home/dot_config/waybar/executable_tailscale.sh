#!/bin/sh
# Waybar module for Tailscale. "tailscale.sh menu" connects or disconnects, or
# copies a device's address. To allow that without sudo, run once:
#   sudo tailscale set --operator=$USER

status=$(tailscale status --json 2>/dev/null)
state=$(echo "$status" | jq -r '.BackendState // empty' 2>/dev/null)

if [ "$1" != menu ]; then
    [ "$state" = Running ] || {
        jq -cn --arg s "${state:-not running}" '{alt: "off", tooltip: "Tailscale: \($s | ascii_downcase)"}'
        exit
    }
    echo "$status" | jq -c '[.Peer[]? | select(.Online) | .DNSName | split(".")[0]] | sort |
        {alt: "on", tooltip: ("Tailscale is connected\n" +
            (if length > 0 then "Online: " + join(", ") else "No other devices online" end) | @html)}'
    exit
fi

[ "$state" = Running ] && action=Disconnect || action=Connect
choice=$({
    echo "$action"
    [ "$state" = Running ] && echo "$status" | jq -r '[.Self, .Peer[]?] | sort_by(.Online | not) | .[] |
        "\(if .Online then "●" else "○" end) \(.DNSName | split(".")[0])  \(.TailscaleIPs[0])"'
} | fuzzel --dmenu --lines 8 --width 44 --prompt 'Tailscale: ')

case $choice in
'') exit ;;
Connect) err=$(timeout 15 tailscale up 2>&1) ;;
Disconnect) err=$(timeout 15 tailscale down 2>&1) ;;
*)
    ip=${choice##* }
    wl-copy "$ip"
    exec notify-send -a Tailscale "Copied $ip" ;;
esac || notify-send -a Tailscale "Couldn't ${choice}" "$err"
pkill -RTMIN+10 -x waybar
