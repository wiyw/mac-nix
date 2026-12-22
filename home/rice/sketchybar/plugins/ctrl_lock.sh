#!/usr/bin/env bash
CONFIG_DIR="$HOME/.config/sketchybar"
source "$CONFIG_DIR/colors.sh"

sketchybar --set "$NAME" label="Lock screen"
if [ "${BUTTON:-}" = "clicked" ]; then
  open -a /System/Library/CoreServices/ScreenSaverEngine.app
fi
