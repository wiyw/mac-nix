#!/usr/bin/env bash
# Seek to the clicked position on the scrubber ($PERCENTAGE comes from the slider).
CONFIG_DIR="$HOME/.config/sketchybar"
source "$CONFIG_DIR/colors.sh"

state_file="${TMPDIR:-/tmp}/sketchybar_music_state"

title=$(nowplaying-cli get title 2>/dev/null)
dur=$(nowplaying-cli get duration 2>/dev/null)
if [ -z "$dur" ] || [ "$dur" = "null" ]; then
  exit 0
fi

target=$(awk -v d="$dur" -v p="${PERCENTAGE:-0}" 'BEGIN { printf "%.0f", d * p / 100 }')

# Prefer the player's own API; nowplaying-cli seek is unreliable for some players.
if pgrep -x Spotify >/dev/null 2>&1; then
  osascript -e "tell application \"Spotify\" to set player position to $target" >/dev/null 2>&1 || true
elif pgrep -x Music >/dev/null 2>&1; then
  osascript -e "tell application \"Music\" to set player position to $target" >/dev/null 2>&1 || true
else
  nowplaying-cli seek "$target" >/dev/null 2>&1 || true
fi

printf '%s|%d|%d|' "$title" "$target" "$(date +%s)" >"$state_file"

sleep 0.3
"$CONFIG_DIR/plugins/music_popup.sh"
