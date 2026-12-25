#!/usr/bin/env bash

DIR="${1:-next}"          # "next" (right) or "prev" (left)

# Find all master-area client IDs (windows with the leftmost x coordinate)
master_ids=$(mmsg get all-clients | python3 -c '
import json, sys

clients = []
for line in sys.stdin:
    line = line.strip()
    if line:
        data = json.loads(line)
        if isinstance(data, list):
            clients = data
        elif isinstance(data, dict):
            clients = data.get("clients", data.get("all_clients", []))

focused = next((c for c in clients if c.get("is_focused") or c.get("focused")), None)
if not focused:
    sys.exit(0)

cur_tags = set(focused.get("tags", []))
cur_mon = focused.get("monitor")

tag_clients = [
    c for c in clients
    if c.get("monitor") == cur_mon
    and (set(c.get("tags", [])) & cur_tags)
    and not c.get("is_floating", False)
    and not c.get("floating", False)
]

if len(tag_clients) < 3:
    sys.exit(0)

def get_x(c):
    if "x" in c:
        return c["x"]
    geom = c.get("geometry") or c.get("geo") or c.get("rect") or {}
    return geom.get("x", 0)

# In deck layout, master is at min_x and all deck tabs share a larger x
xs = [get_x(c) for c in tag_clients]
min_x = min(xs)
max_x = max(xs)

if min_x != max_x:
    for c in tag_clients:
        if get_x(c) == min_x:
            print(c["id"])
')

# Step once in the stack
mmsg dispatch focusstack,"$DIR"

# If focus landed on the master window, step once more to wrap directly into the deck stack
new_id=$(mmsg get focusing-client | python3 -c '
import json, sys
for line in sys.stdin:
    line = line.strip()
    if line:
        d = json.loads(line)
        c = d.get("focusing_client", d)
        if isinstance(c, dict) and "id" in c:
            print(c["id"])
            break
')

if [ -n "$new_id" ] && echo "$master_ids" | grep -qx "$new_id"; then
    mmsg dispatch focusstack,"$DIR"
fi
