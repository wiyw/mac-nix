#!/usr/bin/env bash
# Toggle the control panel (exclusive) and reset it to the main view.
CONFIG_DIR="$HOME/.config/sketchybar"
TARGET=control "$CONFIG_DIR/plugins/popup_toggle.sh"
"$CONFIG_DIR/plugins/ctrl_menu.sh" main
