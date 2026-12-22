#!/usr/bin/env bash
CONFIG_DIR="$HOME/.config/sketchybar"
source "$CONFIG_DIR/colors.sh"

if [ "${BUTTON:-}" = "clicked" ]; then
  blueutil -p toggle 2>/dev/null || blueutil -p 0 2>/dev/null || true
  sleep 1
fi

if [ "$(blueutil -p 2>/dev/null)" = "1" ]; then
  sketchybar --set "$NAME" label="on" icon.color="$BLUE"
else
  sketchybar --set "$NAME" label="off" icon.color="$GREY"
fi
