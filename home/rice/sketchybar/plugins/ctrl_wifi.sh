#!/usr/bin/env bash
CONFIG_DIR="$HOME/.config/sketchybar"
source "$CONFIG_DIR/colors.sh"

en=$(networksetup -listallhardwareports | awk '/Wi-Fi|AirPort/{getline; print $2; exit}')
state=$(networksetup -getairportpower "$en" 2>/dev/null | awk '{print $NF}')

if [ "${BUTTON:-}" = "clicked" ]; then
  if [ "$state" = "On" ]; then
    networksetup -setairportpower "$en" off
  else
    networksetup -setairportpower "$en" on
  fi
  sleep 1
  state=$(networksetup -getairportpower "$en" 2>/dev/null | awk '{print $NF}')
fi

if [ "$state" = "On" ]; then
  ssid=$(networksetup -getairportnetwork "$en" 2>/dev/null | sed -n 's/^Current Wi-Fi Network: //p')
  sketchybar --set "$NAME" label="${ssid:-on}" icon.color="$CYAN"
else
  sketchybar --set "$NAME" label="off" icon.color="$GREY"
fi
