#!/usr/bin/env bash
CONFIG_DIR="$HOME/.config/sketchybar"
source "$CONFIG_DIR/colors.sh"

if [ "${BUTTON:-}" = "clicked" ]; then
  open -a Weather
  exit 0
fi

wx=$(curl -fsS --max-time 5 'https://wttr.in/?format=%t' 2>/dev/null | tr -d '° ')
if [ -n "$wx" ]; then
  sketchybar --set "$NAME" label="$wx" label.color="$YELLOW"
else
  sketchybar --set "$NAME" label="wx --" label.color="$GREY"
fi
