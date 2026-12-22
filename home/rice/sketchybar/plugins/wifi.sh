#!/usr/bin/env bash
# Wi-Fi state. macOS hides the SSID from CLI tools without Location
# permission, so fall back to a plain "wifi" label.
CONFIG_DIR="$HOME/.config/sketchybar"
source "$CONFIG_DIR/colors.sh"

en=$(networksetup -listallhardwareports | awk '/Wi-Fi|AirPort/{getline; print $2; exit}')
state=$(networksetup -getairportpower "$en" 2>/dev/null | awk '{print $NF}')

if [ "$state" = "On" ]; then
  ssid=$(networksetup -getairportnetwork "$en" 2>/dev/null | sed -n 's/^Current Wi-Fi Network: //p')
  sketchybar --set "$NAME" label="${ssid:-wifi}" icon.color="$CYAN"
else
  sketchybar --set "$NAME" label="off" icon.color="$GREY"
fi
