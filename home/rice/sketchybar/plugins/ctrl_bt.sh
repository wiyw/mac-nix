#!/usr/bin/env bash
CONFIG_DIR="$HOME/.config/sketchybar"
source "$CONFIG_DIR/colors.sh"

# Reading ControllerPowerState needs no Bluetooth permission.
state=$(defaults read /Library/Preferences/com.apple.Bluetooth ControllerPowerState 2>/dev/null || echo 0)

if [ "${BUTTON:-}" = "clicked" ]; then
  if [ "$state" = "1" ]; then
    blueutil -p 0 2>/dev/null || true
  else
    blueutil -p 1 2>/dev/null || true
  fi
  sleep 1
  state=$(defaults read /Library/Preferences/com.apple.Bluetooth ControllerPowerState 2>/dev/null || echo 0)
fi

if [ "$state" = "1" ]; then
  sketchybar --set "$NAME" label="on" icon.color="$BLUE"
else
  sketchybar --set "$NAME" label="off" icon.color="$GREY"
fi
