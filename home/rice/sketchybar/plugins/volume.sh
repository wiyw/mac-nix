#!/usr/bin/env bash
CONFIG_DIR="$HOME/.config/sketchybar"
source "$CONFIG_DIR/colors.sh"

if [ "${BUTTON:-}" = "clicked" ]; then
  osascript -e 'set volume output muted not (output muted of (get volume settings))'
fi

vol=$(osascript -e 'output volume of (get volume settings)' 2>/dev/null || echo 0)
muted=$(osascript -e 'output muted of (get volume settings)' 2>/dev/null || echo false)
if [ "$muted" = "true" ]; then
  sketchybar --set "$NAME" label="muted" icon.color="$RED"
else
  sketchybar --set "$NAME" label="${vol}%" icon.color="$PURPLE"
fi
