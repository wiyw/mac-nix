#!/usr/bin/env bash
# Toggle the control panel and always reopen it on the main view.
CONFIG_DIR="$HOME/.config/sketchybar"
source "$CONFIG_DIR/colors.sh"

sketchybar --set control popup.drawing=toggle
"$CONFIG_DIR/plugins/ctrl_menu.sh" main
