#!/usr/bin/env bash
# Switch the control panel between the main view and its submenus.
CONFIG_DIR="$HOME/.config/sketchybar"
source "$CONFIG_DIR/colors.sh"

MAIN=(ctrl_volume ctrl_wifi ctrl_bt ctrl_battery ctrl_cpu ctrl_lock ctrl_sleep)
DETAIL=(
  det_back
  det_volume_mute det_volume_up det_volume_down det_volume_settings
  det_wifi_toggle det_wifi_settings
  det_bt_toggle det_bt_settings
  det_bat_settings
  det_cpu_monitor
  det_focus_toggle det_focus_settings
)

hide_all() {
  for i in "${MAIN[@]}" "${DETAIL[@]}"; do
    sketchybar --set "$i" drawing=off
  done
}

show() {
  for i in "$@"; do
    sketchybar --set "$i" drawing=on
  done
}

case "${1:-main}" in
  main)
    hide_all
    show "${MAIN[@]}"
    ;;
  volume)
    hide_all
    show det_back det_volume_mute det_volume_up det_volume_down det_volume_settings
    ;;
  wifi)
    hide_all
    show det_back det_wifi_toggle det_wifi_settings
    ;;
  bt)
    hide_all
    show det_back det_bt_toggle det_bt_settings
    ;;
  battery)
    hide_all
    show det_back det_bat_settings
    ;;
  cpu)
    hide_all
    show det_back det_cpu_monitor
    ;;
  focus)
    hide_all
    show det_back det_focus_toggle det_focus_settings
    ;;
esac
