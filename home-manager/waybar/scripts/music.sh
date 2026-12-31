#!/usr/bin/env bash

print_state() {
  title=$(playerctl metadata --format '{{title}}' 2>/dev/null)
  status=$(playerctl status 2>/dev/null)
  if [ -z "$title" ] || [ "$status" = "Stopped" ] || [ -z "$status" ]; then
    printf '{"text":"nothing playing.","class":"stopped"}\n'
  else
    escaped=$(printf '%s' "$title" | sed 's/\\/\\\\/g; s/"/\\"/g')
    printf '{"text":"%s","class":"%s"}\n' "$escaped" "${status,,}"
  fi
}

while true; do
  print_state
  playerctl --follow metadata --format '{{title}}' 2>/dev/null | while IFS= read -r _; do
    print_state
  done
  sleep 2
done
