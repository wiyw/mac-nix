#!/usr/bin/env bash
CONFIG_DIR="$HOME/.config/sketchybar"
source "$CONFIG_DIR/colors.sh"

pct=$(pmset -g batt | grep -oE '[0-9]+%' | head -1 | tr -d '%')
pct=${pct:-100}
on_ac=$(pmset -g batt | head -1 | grep -c "AC Power" || true)

if [ "$on_ac" = "1" ]; then
  sketchybar --set "$NAME" icon.color="$GREEN" label="${pct}%+"
else
  color="$GREEN"
  [ "$pct" -le 50 ] && color="$YELLOW"
  [ "$pct" -le 20 ] && color="$RED"
  sketchybar --set "$NAME" icon.color="$color" label="${pct}%"
fi
