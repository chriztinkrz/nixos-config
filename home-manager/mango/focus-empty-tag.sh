#!/usr/bin/env bash

empty_tag=$(mmsg get all-tags | python3 -c '
import json, sys

for line in sys.stdin:
    line = line.strip()
    if not line:
        continue
    data = json.loads(line)
    if "all_tags" in data:
        # Check the first (or focused) monitor entry
        tags = data["all_tags"][0]["tags"]
        for t in tags:
            if t.get("client_count", 0) == 0:
                print(t["index"])
                sys.exit(0)
')

if [ -n "$empty_tag" ]; then
    if [ "$1" = "--move" ]; then
        mmsg dispatch tag,"$empty_tag"
    else
        mmsg dispatch view,"$empty_tag"
    fi
fi
