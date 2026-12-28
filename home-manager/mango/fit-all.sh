#!/usr/bin/env bash
# Fit all non-floating windows on the active scroller ("S") tag into the screen:
#   N windows -> proportion = round(1.0 / N, 2)  (e.g., 2 -> 0.50, 3 -> 0.33, 4 -> 0.25)

set -u

python3 -c '
import json, subprocess

def query_json(args):
    res = subprocess.run(["mmsg", *args], capture_output=True, text=True)
    for line in res.stdout.splitlines():
        line = line.strip()
        if not line:
            continue
        try:
            return json.loads(line)
        except json.JSONDecodeError:
            continue
    return {}

tags_data = query_json(["get", "all-tags"])
monitors = tags_data.get("all_tags") or []
if not monitors:
    raise SystemExit(0)

focus_data = query_json(["get", "focusing-client"])
focus_obj = focus_data.get("focusing_client", focus_data) if isinstance(focus_data, dict) else {}
cur_mon = focus_obj.get("monitor") if isinstance(focus_obj, dict) else None

mon_entry = next(
    (m for m in monitors if m.get("monitor") == cur_mon or m.get("focused") or m.get("is_focused")),
    monitors[0]
)
mon_name = mon_entry.get("monitor", "")
tags = mon_entry.get("tags", [])

active_tags = [t for t in tags if t.get("is_active")]
if not active_tags:
    raise SystemExit(0)

scroller_tag = next(
    (t for t in active_tags if t.get("layout") in ("S", "scroller", "vertical_scroller")),
    None
)
if not scroller_tag:
    raise SystemExit(0)

active_indices = {t.get("index") for t in active_tags}

clients_data = query_json(["get", "all-clients"])
if isinstance(clients_data, list):
    clients = clients_data
elif isinstance(clients_data, dict):
    clients = clients_data.get("clients") or clients_data.get("all_clients") or []
else:
    clients = []

targets = []
for c in clients:
    if not isinstance(c, dict):
        continue
    if c.get("monitor") != mon_name:
        continue
    if c.get("is_floating") or c.get("floating"):
        continue
    c_tags = set(c.get("tags") or [])
    if c_tags & active_indices and "id" in c:
        targets.append(c["id"])

count = len(targets)
if count == 0:
    raise SystemExit(0)

prop = "1.0" if count == 1 else f"{1.0 / count:.2f}"

for cid in targets:
    subprocess.run(
        ["mmsg", "dispatch", f"set_proportion,{prop}", f"client,{cid}"],
        stdout=subprocess.DEVNULL,
        stderr=subprocess.DEVNULL,
        check=False,
    )

focus_id = focus_obj.get("id") if isinstance(focus_obj, dict) else None
if focus_id is not None:
    subprocess.run(
        ["mmsg", "dispatch", "focusclient", f"client,{focus_id}"],
        stdout=subprocess.DEVNULL,
        stderr=subprocess.DEVNULL,
        check=False,
    )
'
