#!/usr/bin/env bash
# rice - turn the rice on/off on the fly without quitting anything.
#   rice off | on | status
#   rice bar on|off|toggle
#   rice wm on|off            (wm off = AeroSpace "quiet" mode, no keybindings)
#   rice borders on|off
set -u
export PATH="/opt/homebrew/bin:/opt/homebrew/sbin:$PATH"

BORDER_WIDTH=3.0

bar_hidden() {
  sketchybar --query bar 2>/dev/null | grep -A30 '"hidden"' | grep -o '"hidden": "[a-z]*"' | head -1 | grep -o '[a-z]*"$' | tr -d '"'
}

# Show/hide the native menu bar (applies immediately, no logout).
native_menu() {
  case "$1" in
    on) osascript -e 'tell application "System Events" to set autohide menu bar of dock preferences to false' >/dev/null 2>&1 || true ;;
    off) osascript -e 'tell application "System Events" to set autohide menu bar of dock preferences to true' >/dev/null 2>&1 || true ;;
  esac
}

bar() {
  case "${1:-toggle}" in
    on)
      sketchybar --bar hidden=off
      native_menu off
      ;;
    off)
      sketchybar --bar hidden=on
      native_menu on
      ;;
    toggle) [ "$(bar_hidden)" = "on" ] && bar on || bar off ;;
  esac
}

wm() {
  case "${1:-}" in
    on) aerospace mode main ;;
    off) aerospace mode quiet ;;
    *) aerospace list-modes ;;
  esac
}

borders() {
  case "${1:-}" in
    on) borders width="$BORDER_WIDTH" >/dev/null 2>&1 || true ;;
    off) borders width=0 >/dev/null 2>&1 || true ;;
  esac
}

case "${1:-status}" in
  on)
    bar on
    wm on
    borders on
    ;;
  off)
    bar off
    wm off
    borders off
    ;;
  bar) bar "${2:-toggle}" ;;
  wm) wm "${2:-}" ;;
  borders) borders "${2:-}" ;;
  status)
    echo "bar:     hidden=$(bar_hidden)"
    echo "wm mode: $(aerospace config --get mode --keys 2>/dev/null | head -1 || true) (main|quiet)"
    echo "borders: $(pgrep -x borders >/dev/null && echo running || echo stopped)"
    ;;
  *)
    echo "usage: rice on|off|status [bar|wm|borders on|off]" >&2
    exit 1
    ;;
esac
