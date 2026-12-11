#!/usr/bin/env bash
hyprlock &
sleep 1
vicinae server &
awww-daemon &
wait
