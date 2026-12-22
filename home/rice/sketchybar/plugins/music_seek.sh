#!/usr/bin/env bash
# Seek to the clicked position on the scrubber ($PERCENTAGE comes from the slider).
CONFIG_DIR="$HOME/.config/sketchybar"
source "$CONFIG_DIR/colors.sh"

dur=$(nowplaying-cli get duration 2>/dev/null)
if [ -z "$dur" ] || [ "$dur" = "null" ]; then
  exit 0
fi

target=$(awk -v d="$dur" -v p="${PERCENTAGE:-0}" 'BEGIN { printf "%.0f", d * p / 100 }')
nowplaying-cli seek "$target" >/dev/null 2>&1 || true
sleep 0.3
"$CONFIG_DIR/plugins/music_popup.sh"
