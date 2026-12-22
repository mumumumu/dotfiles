#!/usr/bin/env python3
"""Feed niri workspace states to yambar's script module.

Prints one tag per named workspace: focused, urgent, empty or unfocused.
"""
import json
import subprocess

NAMES = ["term", "web", "notes", "media", "chat", "rand"]


def states():
    out = subprocess.run(["niri", "msg", "--json", "workspaces"],
                         capture_output=True, text=True, check=True).stdout
    by_name = {w["name"]: w for w in json.loads(out) if w.get("name")}
    result = []
    for name in NAMES:
        w = by_name.get(name, {})
        if w.get("is_focused"):
            state = "focused"
        elif w.get("is_urgent"):
            state = "urgent"
        elif w.get("active_window_id") is None:
            state = "empty"
        else:
            state = "unfocused"
        result.append((name, state))
    return result


last = None
events = subprocess.Popen(["niri", "msg", "--json", "event-stream"],
                          stdout=subprocess.PIPE, text=True)
for line in events.stdout:
    if '"Workspace' not in line and '"Window' not in line:
        continue
    now = states()
    if now != last:
        last = now
        print("".join(f"{n}|string|{s}\n" for n, s in now), flush=True)
