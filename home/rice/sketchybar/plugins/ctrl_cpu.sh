#!/usr/bin/env bash
cores=$(sysctl -n hw.ncpu 2>/dev/null || echo 1)
cpu=$(ps -A -o %cpu= | awk -v n="$cores" '{s+=$1} END {printf "%d", s/n}')
free=$(memory_pressure 2>/dev/null | sed -n 's/.*System-wide memory free percentage: \([0-9]*\)%/\1/p')
used=$((100 - ${free:-0}))
sketchybar --set "$NAME" label="cpu ${cpu}%  mem ${used}%"

if [ "${BUTTON:-}" = "clicked" ]; then
  open -a "Activity Monitor"
fi
