#!/usr/bin/env bash
# Toggle the control panel and refresh its rows.
CONFIG_DIR="$HOME/.config/sketchybar"
source "$CONFIG_DIR/colors.sh"

sketchybar --set control popup.drawing=toggle

for n in ctrl_volume ctrl_wifi ctrl_bt ctrl_battery ctrl_cpu; do
  NAME=$n "$CONFIG_DIR/plugins/$n.sh" >/dev/null 2>&1 &
done
