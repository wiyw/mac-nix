#!/usr/bin/env bash
# A one-pixel star that twinkles.
CONFIG_DIR="$HOME/.config/sketchybar"
source "$CONFIG_DIR/colors.sh"

glyphs=("." "*" "+" "·")
colors=("$PURPLE" "$CYAN" "$BLUE" "$FG_DIM")

sketchybar --set "$NAME" \
  icon="${glyphs[$((RANDOM % ${#glyphs[@]}))]}" \
  icon.color="${colors[$((RANDOM % ${#colors[@]}))]}"
