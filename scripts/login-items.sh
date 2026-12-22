#!/usr/bin/env bash
# Re-create the login items captured from the original machine.
# macOS keeps login items across config changes, so this is only needed on a
# fresh machine. System Events may ask for Automation permission the first time.
set -euo pipefail

items=(
  "/Applications/Google Drive.app"
  "/Applications/AudioPriorityBar.app"
  "/Applications/Muro.app"
  "/Applications/Spacify.app"
  "/Applications/Glimmik.app"
  "/Applications/OrbStack.app"
  "/Applications/Thaw.app"
  "/Applications/KeyClu.app"
  "/Applications/MaCursor.app"
  "/Applications/Vorssaint.app"
  "/Applications/vesktop.app"
  "/Applications/Glorious Core.app"
)

for app in "${items[@]}"; do
  osascript <<EOF
tell application "System Events"
  set p to "$app"
  try
    delete (every login item whose path is p)
  end try
  make login item at end with properties {path:p, hidden:false}
end tell
EOF
done
