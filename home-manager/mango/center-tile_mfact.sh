#!/usr/bin/env bash
# Auto-adjust mfact in center_tile ("CT") layout based on active tag client count:
#   >= 3 windows -> 1.33
#   <= 2 windows -> 1.50

python3 -u -c '
import json, subprocess

last_state = None  # (monitor, tuple_of_active_indices, target_mfact)

def evaluate(raw_line):
    global last_state
    raw_line = raw_line.strip()
    if not raw_line:
        return
    try:
        data = json.loads(raw_line)
    except json.JSONDecodeError:
        return

    monitors = data.get("all_tags")
    if not monitors:
        return

    mon_entry = next(
        (m for m in monitors if m.get("focused") or m.get("is_focused")),
        monitors[0]
    )
    mon_name = mon_entry.get("monitor", "")
    tags = mon_entry.get("tags", [])

    active_tags = [t for t in tags if t.get("is_active")]
    if not active_tags:
        return

    # Use the first active tag (or primary CT tag if viewing multiple tags)
    ct_tag = next(
        (t for t in active_tags if t.get("layout") in ("CT", "center_tile")),
        None
    )
    if not ct_tag:
        last_state = None
        return

    count = ct_tag.get("client_count", 0)
    target = "1.33" if count >= 3 else "1.50"

    active_ids = tuple(t.get("index") for t in active_tags)
    state = (mon_name, active_ids, target)
    if state != last_state:
        subprocess.run(["mmsg", "dispatch", f"setmfact,{target}"], check=False)
        last_state = state

init = subprocess.run(["mmsg", "get", "all-tags"], capture_output=True, text=True)
for line in init.stdout.splitlines():
    evaluate(line)

proc = subprocess.Popen(["mmsg", "watch", "all-tags"], stdout=subprocess.PIPE, text=True)
for line in proc.stdout:
    evaluate(line)
'
