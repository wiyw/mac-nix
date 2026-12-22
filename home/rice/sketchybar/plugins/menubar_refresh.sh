#!/usr/bin/env bash
# Rebuild the ALL popup rows from the currently running menu bar apps.
CONFIG_DIR="$HOME/.config/sketchybar"
source "$CONFIG_DIR/colors.sh"

sketchybar --remove '/all_app_.*/' 2>/dev/null || true

index=0
while IFS= read -r app; do
  [ -n "$app" ] || continue
  [ -d "$app" ] || continue
  # only top-level apps, not helper bundles nested inside another app
  case "$(dirname "$app")" in
    /Applications | "$HOME/Applications" | "$HOME/Applications/Home Manager Apps") ;;
    *) continue ;;
  esac
  name=$(basename "$app" .app)
  case "$name" in
    *Updater* | *Scripts* | *Helper* | *Agent* | *Daemon*) continue ;;
  esac
  index=$((index + 1))
  sketchybar --add item "all_app_$index" popup.all \
    --set "all_app_$index" \
      icon.drawing=off \
      label="$name" \
      label.font="Silkscreen:Regular:11.0" \
      label.color="$FG" \
      label.padding_left=12 \
      label.padding_right=12 \
      width=200 \
      background.height=26 \
      background.drawing=off \
      click_script="open -a '$app'; sketchybar --set all popup.drawing=off"
done < <(
  lsappinfo list |
    awk '
      /bundle path=/ { path = $0; sub(/.*bundle path="/, "", path); sub(/".*/, "", path) }
      /type="UIElement"/ { if (path != "") print path; path = "" }
    ' |
    sort -u |
    grep '^/' |
    grep -v '^/System/' |
    grep -v 'SketchyBar.app' || true
)
