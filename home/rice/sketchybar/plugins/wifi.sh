#!/usr/bin/env bash
iface=$(route get default 2>/dev/null | awk '/interface:/{print $2}')
ssid="off"
if [ -n "$iface" ]; then
  ssid=$(networksetup -getairportnetwork "$iface" 2>/dev/null | sed -n 's/^Current Wi-Fi Network: //p')
  ssid=${ssid:-wired}
fi
sketchybar --set "$NAME" label="$ssid"
