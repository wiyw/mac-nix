#!/usr/bin/env bash
# Close bar popups when focus moves elsewhere.
CONFIG_DIR="$HOME/.config/sketchybar"
export PATH="/opt/homebrew/bin:/opt/homebrew/sbin:$PATH"
sketchybar --set control popup.drawing=off --set launch popup.drawing=off --set all popup.drawing=off --set music popup.drawing=off
"$CONFIG_DIR/plugins/ctrl_menu.sh" main 2>/dev/null || true
