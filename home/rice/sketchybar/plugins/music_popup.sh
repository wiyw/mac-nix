#!/usr/bin/env bash
# Music popup: time label + seek scrubber.
CONFIG_DIR="$HOME/.config/sketchybar"
source "$CONFIG_DIR/colors.sh"

fmt() { # seconds -> m:ss
  local s=${1%%.*}
  [ -n "$s" ] || s=0
  printf '%d:%02d' $((s / 60)) $((s % 60))
}

dur=$(nowplaying-cli get duration 2>/dev/null)
pos=$(nowplaying-cli get elapsedTime 2>/dev/null)

# A slider click arrives with PERCENTAGE set: seek there.
if [ -n "${PERCENTAGE:-}" ] && [ -n "$dur" ] && [ "$dur" != "null" ]; then
  target=$(awk -v d="$dur" -v p="$PERCENTAGE" 'BEGIN { printf "%.0f", d * p / 100 }')
  nowplaying-cli seek "$target" >/dev/null 2>&1 || true
  sleep 0.3
  pos=$(nowplaying-cli get elapsedTime 2>/dev/null)
fi

if [ -z "$dur" ] || [ "$dur" = "null" ]; then
  sketchybar --set mpop_time label="no track" --set mpop_progress slider.percentage=0
  exit 0
fi

pct=$(awk -v p="${pos:-0}" -v d="$dur" 'BEGIN { if (d > 0) printf "%d", p * 100 / d; else print 0 }')
sketchybar --set mpop_time label="$(fmt "${pos:-0}") / $(fmt "$dur")"
sketchybar --set mpop_progress slider.percentage="$pct"
