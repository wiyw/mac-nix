#!/usr/bin/env bash
vol=$(osascript -e 'output volume of (get volume settings)' 2>/dev/null || echo 0)
sketchybar --set "$NAME" label="${vol}%"
