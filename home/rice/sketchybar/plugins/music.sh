#!/usr/bin/env bash
# Now-playing widget: shows the current track, click toggles playback.
CONFIG_DIR="$HOME/.config/sketchybar"
source "$CONFIG_DIR/colors.sh"

if [ "${BUTTON:-}" = "clicked" ]; then
  nowplaying-cli togglePlayPause >/dev/null 2>&1 || true
  sleep 0.3
fi

title=$(nowplaying-cli get title 2>/dev/null)
artist=$(nowplaying-cli get artist 2>/dev/null)
rate=$(nowplaying-cli get playbackRate 2>/dev/null)

if [ -z "$title" ] || [ "$title" = "null" ]; then
  sketchybar --set "$NAME" icon="$(printf '\uf001')" icon.color="$GREY" label="silence"
  exit 0
fi

if [ "$rate" = "1" ]; then
  marker=">"
else
  marker="||"
fi

sketchybar --set "$NAME" icon="$(printf '\uf001')" icon.color="$GREEN" label="$marker $artist - $title"
