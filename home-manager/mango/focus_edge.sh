#!/usr/bin/env bash
# usage: edge.sh left|right
for _ in {1..10}; do
  mmsg dispatch "focusdir,$1"
done
