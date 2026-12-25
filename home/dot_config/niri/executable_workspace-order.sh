#!/bin/bash
# Keep empty workspaces below the ones with windows, so three-finger swipes
# don't stop on them. Named workspaces otherwise stay in config.kdl's order.
# Waits while you're on an empty workspace, so it doesn't move under you.
config=${XDG_CONFIG_HOME:-$HOME/.config}/niri/config.kdl

# Print "index reference" for the first workspace that's out of place, if any
next_move() {
    names=$(sed -n 's/^workspace "\([^"]*\)".*/\1/p' "$config" | jq -Rn '[inputs]')
    niri msg --json workspaces | jq -r --argjson names "$names" '
      [ group_by(.output)[]
        | select(any(.[]; .is_active and .active_window_id == null) | not)
        | sort_by(.idx) as $now
        | ($now | sort_by(
            (if .active_window_id != null then 0 else 1 end),
            (.name as $n | if $n == null then 1000 else ($names | index($n)) // 999 end),
            .idx)) as $want
        | first(range($now | length) | select($now[.].id != $want[.].id)) as $i
        | "\($now[$i].idx) \($want[$i].name // $want[$i].idx)"
      ] | first // empty'
}

arrange() {
    for _ in {1..20}; do
        move=$(next_move)
        [ -n "$move" ] || return
        niri msg action move-workspace-to-index --reference "${move#* }" "${move%% *}" || return
    done
}

arrange
niri msg --json event-stream |
    grep --line-buffered -E '^\{"Workspace(sChanged|Activated|ActiveWindowChanged)"' |
    while read -r _; do
        while read -r -t 0.4 _; do :; done # let animations and bursts of events finish
        arrange
    done
