#!/usr/bin/env bash
# Highlight the focused AeroSpace workspace.
CONFIG_DIR="$HOME/.config/sketchybar"
source "$CONFIG_DIR/colors.sh"

FOCUSED="${FOCUSED_WORKSPACE:-${AEROSPACE_FOCUSED_WORKSPACE:-1}}"

for sid in 1 2 3 4 5 6; do
  if [ "$sid" = "$FOCUSED" ]; then
    sketchybar --set ws$sid background.drawing=on background.color="$BLUE" icon.color="$BG_DARK"
  else
    sketchybar --set ws$sid background.drawing=off icon.color="$FG_DIM"
  fi
done
