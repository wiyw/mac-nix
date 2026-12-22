#!/usr/bin/env bash
# Music popup: time label + scrubber position.
# The media player often reports elapsedTime as 0 forever, so progress is
# tracked locally: state = title|accumulated_seconds|segment_start_epoch.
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

c_title=""
c_acc=0
c_start=$now
if [ -f "$state_file" ]; then
  IFS='|' read -r c_title c_acc c_start <"$state_file" || true
fi

if [ "$title" != "$c_title" ]; then
  c_acc=0
  c_start=$now
fi

# The player reports a real position: trust it.
if [ -n "$reported" ] && [ "$reported" != "null" ] && [ "${reported%%.*}" -gt 0 ] 2>/dev/null; then
  c_acc=${reported%%.*}
  c_start=$now
fi

if [ "$rate" = "1" ]; then
  elapsed=$((c_acc + now - c_start))
else
  # Paused: fold the playing segment into the accumulator.
  c_acc=$((c_acc + now - c_start))
  c_start=$now
  elapsed=$c_acc
fi

dur_i=${dur%%.*}
[ "$elapsed" -gt "$dur_i" ] && elapsed=$dur_i
[ "$elapsed" -lt 0 ] && elapsed=0

printf '%s|%d|%d' "$title" "$c_acc" "$c_start" >"$state_file"

pct=$(awk -v p="$elapsed" -v d="$dur" 'BEGIN { if (d > 0) printf "%d", p * 100 / d; else print 0 }')
sketchybar --set mpop_time label="$(fmt "$elapsed") / $(fmt "$dur")"
sketchybar --set mpop_progress slider.percentage="$pct"
