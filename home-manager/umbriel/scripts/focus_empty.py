#!/usr/bin/env python3
import json
import subprocess
import sys

proc = subprocess.Popen(
    ["umbriel", "subscribe", "workspaces"],
    stdout=subprocess.PIPE,
    stderr=subprocess.DEVNULL,
    text=True,
)

target = None
try:
    assert proc.stdout is not None
    for line in proc.stdout:
        msg = json.loads(line)
        if msg.get("event") == "workspaces":
            empty = [
                ws["index"]
                for ws in msg.get("data", [])
                if not ws.get("occupied") and ws.get("window_count", 0) == 0
            ]
            if empty:
                target = min(empty)
            break
finally:
    proc.terminate()
    try:
        proc.wait(timeout=0.1)
    except subprocess.TimeoutExpired:
        proc.kill()

if target is not None:
    subprocess.run(
        ["umbriel", "msg", "workspace-switch", "--index", str(target)],
        check=False,
    )
