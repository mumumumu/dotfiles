#!/bin/sh
# Focus the next workspace up or down that has windows. Usage: workspace.sh up|down
idx=$(niri msg --json workspaces | jq -r --arg d "$1" '
  (.[] | select(.is_focused)) as $f
  | map(select(.output == $f.output and .active_window_id != null))
  | sort_by(.idx)
  | if $d == "down" then map(select(.idx > $f.idx)) | first
    else map(select(.idx < $f.idx)) | last end
  | .idx // empty')
[ -z "$idx" ] || exec niri msg action focus-workspace "$idx"
