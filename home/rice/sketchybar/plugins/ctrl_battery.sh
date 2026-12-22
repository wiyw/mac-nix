#!/usr/bin/env bash
CONFIG_DIR="$HOME/.config/sketchybar"
source "$CONFIG_DIR/colors.sh"

pct=$(pmset -g batt | grep -oE '[0-9]+%' | head -1 | tr -d '%')
time=$(pmset -g batt | grep -oE '[0-9]+:[0-9]+ remaining' | head -1)
sketchybar --set "$NAME" label="${pct:-?}% ${time:-}"

if [ "${BUTTON:-}" = "clicked" ]; then
  open "x-apple.systempreferences:com.apple.Battery-Settings.extension"
fi
