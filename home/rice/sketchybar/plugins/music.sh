#!/usr/bin/env bash
# Now-playing widget. Only updates on change: a repeated --set restarts
# the scroll animation.
CONFIG_DIR="$HOME/.config/sketchybar"
source "$CONFIG_DIR/colors.sh"

cache="${TMPDIR:-/tmp}/sketchybar_music_label"

title=$(nowplaying-cli get title 2>/dev/null)
artist=$(nowplaying-cli get artist 2>/dev/null)
rate=$(nowplaying-cli get playbackRate 2>/dev/null)

if [ -z "$title" ] || [ "$title" = "null" ]; then
  label="silence"
else
  if [ "$rate" = "1" ]; then
    marker=">"
  else
    marker="||"
  fi
  label="$marker $artist - $title"
fi

if [ "$(cat "$cache" 2>/dev/null)" != "$label" ]; then
  printf '%s' "$label" >"$cache"
  sketchybar --set "$NAME" label="$label"
fi
