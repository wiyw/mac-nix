#!/usr/bin/env bash
CONFIG_DIR="$HOME/.config/sketchybar"
source "$CONFIG_DIR/colors.sh"

state=$(blueutil -p 2>/dev/null)

if [ "${BUTTON:-}" = "clicked" ]; then
  if [ "$state" = "1" ]; then
    blueutil -p 0 2>/dev/null || true
  else
    blueutil -p 1 2>/dev/null || true
  fi
  sleep 1
  state=$(blueutil -p 2>/dev/null)
fi

if [ "$state" = "1" ]; then
  sketchybar --set "$NAME" label="on" icon.color="$BLUE"
else
  sketchybar --set "$NAME" label="off" icon.color="$GREY"
fi
