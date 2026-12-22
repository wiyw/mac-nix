#!/usr/bin/env bash
sketchybar --set "$NAME" label="Sleep"
if [ "${BUTTON:-}" = "clicked" ]; then
  pmset sleepnow
fi
