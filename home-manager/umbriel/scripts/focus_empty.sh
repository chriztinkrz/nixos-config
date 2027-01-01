#!/usr/bin/env sh
set -eu

target=$(
  timeout 0.5s umbriel subscribe workspaces 2>/dev/null \
    | jq -r '
        select(.event == "workspaces")
        | ([.data[] | select(.occupied == false and .window_count == 0)] | sort_by(.index))[0].index // empty
      ' \
    | head -n 1
) || true

if [ -n "$target" ]; then
  exec umbriel msg workspace-switch --index "$target"
fi
