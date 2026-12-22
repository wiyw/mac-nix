#!/usr/bin/env bash
sketchybar --set "$NAME" label="Lock screen"
if [ "${BUTTON:-}" = "clicked" ]; then
  osascript -e 'tell application "System Events" to keystroke "q" using {command down, control down}'
fi
