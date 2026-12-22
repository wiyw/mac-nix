#!/usr/bin/env bash
# Exclusive popup toggle: only one bar popup is open at a time.
CONFIG_DIR="$HOME/.config/sketchybar"
TARGET=${TARGET:-control}
export PATH="/opt/homebrew/bin:/opt/homebrew/sbin:$PATH"

state=$(sketchybar --query "$TARGET" 2>/dev/null |
  awk '/"popup": \{/ { p = 1 } p && /"drawing":/ { gsub(/[",]/, "", $2); print $2; exit }')

if [ "$state" = "on" ]; then
  sketchybar --set "$TARGET" popup.drawing=off
else
  sketchybar \
    --set control popup.drawing=off \
    --set launch popup.drawing=off \
    --set all popup.drawing=off \
    --set music popup.drawing=off
  sketchybar --set "$TARGET" popup.drawing=on
fi
