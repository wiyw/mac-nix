#!/usr/bin/env bash
# Close bar popups when focus moves elsewhere.
# Events caused by our own popup windows must not close them.
CONFIG_DIR="$HOME/.config/sketchybar"
export PATH="/opt/homebrew/bin:/opt/homebrew/sbin:$PATH"

case "${INFO:-}" in
  "" | SketchyBar | sketchybar) exit 0 ;;
esac

sketchybar --set control popup.drawing=off --set launch popup.drawing=off --set all popup.drawing=off --set music popup.drawing=off --set moon popup.drawing=off
"$CONFIG_DIR/plugins/ctrl_menu.sh" main 2>/dev/null || true
