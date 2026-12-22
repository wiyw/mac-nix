#!/usr/bin/env bash
CONFIG_DIR="$HOME/.config/sketchybar"
source "$CONFIG_DIR/colors.sh"

iface=$(route get default 2>/dev/null | awk '/interface:/{print $2}')
state=$(networksetup -getairportpower "$iface" 2>/dev/null | awk '{print $NF}')

if [ "${BUTTON:-}" = "clicked" ]; then
  if [ "$state" = "On" ]; then
    networksetup -setairportpower "$iface" off
  else
    networksetup -setairportpower "$iface" on
  fi
  sleep 1
  state=$(networksetup -getairportpower "$iface" 2>/dev/null | awk '{print $NF}')
fi

if [ "$state" = "On" ]; then
  ssid=$(networksetup -getairportnetwork "$iface" 2>/dev/null | sed -n 's/^Current Wi-Fi Network: //p')
  sketchybar --set "$NAME" label="${ssid:-on}" icon.color="$CYAN"
else
  sketchybar --set "$NAME" label="off" icon.color="$GREY"
fi
