#!/usr/bin/env bash
# Music popup: time label + scrubber position.
CONFIG_DIR="$HOME/.config/sketchybar"
source "$CONFIG_DIR/colors.sh"

fmt() { # seconds -> m:ss
  local s=${1%%.*}
  [ -n "$s" ] || s=0
  printf '%d:%02d' $((s / 60)) $((s % 60))
}

dur=$(nowplaying-cli get duration 2>/dev/null)
pos=$(nowplaying-cli get elapsedTime 2>/dev/null)

if [ -z "$dur" ] || [ "$dur" = "null" ]; then
  sketchybar --set mpop_time label="no track" --set mpop_progress slider.percentage=0
  exit 0
fi

pct=$(awk -v p="${pos:-0}" -v d="$dur" 'BEGIN { if (d > 0) printf "%d", p * 100 / d; else print 0 }')
sketchybar --set mpop_time label="$(fmt "${pos:-0}") / $(fmt "$dur")"
sketchybar --set mpop_progress slider.percentage="$pct"
