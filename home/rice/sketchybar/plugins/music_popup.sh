#!/usr/bin/env bash
# Music popup: time label + scrubber position.
# Position comes from the player itself when it exposes one (Spotify/Music via
# AppleScript); otherwise it is tracked locally from a timestamp cache,
# resynced whenever the player publishes a fresh elapsed time.
# Cache format: title|accumulated_seconds|segment_start_epoch|last_reported
CONFIG_DIR="$HOME/.config/sketchybar"
source "$CONFIG_DIR/colors.sh"

state_file="${TMPDIR:-/tmp}/sketchybar_music_state"

fmt() { # seconds -> m:ss
  local s=${1%%.*}
  [ -n "$s" ] || s=0
  printf '%d:%02d' $((s / 60)) $((s % 60))
}

title=$(nowplaying-cli get title 2>/dev/null)
dur=$(nowplaying-cli get duration 2>/dev/null)
rate=$(nowplaying-cli get playbackRate 2>/dev/null)
reported=$(nowplaying-cli get elapsedTime 2>/dev/null)
now=$(date +%s)

if [ -z "$title" ] || [ "$title" = "null" ] || [ -z "$dur" ] || [ "$dur" = "null" ]; then
  rm -f "$state_file"
  sketchybar --set mpop_time label="no track" --set mpop_progress slider.percentage=0
  exit 0
fi

# Exact position straight from the player, if it answers.
exact=""
if pgrep -x Spotify >/dev/null 2>&1; then
  exact=$(osascript -e 'tell application "Spotify" to player position' 2>/dev/null)
elif pgrep -x Music >/dev/null 2>&1; then
  exact=$(osascript -e 'tell application "Music" to player position' 2>/dev/null)
fi

c_title=""
c_acc=0
c_start=$now
c_reported=""
if [ -f "$state_file" ]; then
  IFS='|' read -r c_title c_acc c_start c_reported <"$state_file" || true
fi

if [ "$title" != "$c_title" ]; then
  c_acc=0
  c_start=$now
fi

# A newly published elapsed time is a good resync point.
if [ -n "$reported" ] && [ "$reported" != "null" ] && [ "$reported" != "$c_reported" ] &&
  [ "${reported%%.*}" -gt 0 ] 2>/dev/null; then
  c_acc=${reported%%.*}
  c_start=$now
fi

if [ -n "$exact" ] && [ "${exact%%.*}" -ge 0 ] 2>/dev/null; then
  elapsed=${exact%%.*}
  c_acc=$elapsed
  c_start=$now
elif [ "$rate" = "1" ]; then
  elapsed=$((c_acc + now - c_start))
else
  c_acc=$((c_acc + now - c_start))
  c_start=$now
  elapsed=$c_acc
fi

dur_i=${dur%%.*}
[ "$elapsed" -gt "$dur_i" ] && elapsed=$dur_i
[ "$elapsed" -lt 0 ] && elapsed=0

printf '%s|%d|%d|%s' "$title" "$c_acc" "$c_start" "$reported" >"$state_file"

pct=$(awk -v p="$elapsed" -v d="$dur" 'BEGIN { if (d > 0) printf "%d", p * 100 / d; else print 0 }')
sketchybar --set mpop_time label="$(fmt "$elapsed") / $(fmt "$dur")"
sketchybar --set mpop_progress slider.percentage="$pct"
