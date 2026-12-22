#!/usr/bin/env bash
# Safari minimalist tweaks. Quit Safari first so it does not overwrite them.
set -euo pipefail

defaults export com.apple.Safari "${TMPDIR:-/tmp}/com.apple.Safari.backup.plist" 2>/dev/null || true

defaults write com.apple.Safari ShowFavoritesBar -bool false
defaults write com.apple.Safari ShowFullURLInSmartSearchField -bool true
defaults write com.apple.Safari IncludeDevelopMenu -bool true
defaults write com.apple.Safari WebKitDeveloperExtrasEnabledPreferenceKey -bool true

echo "Safari defaults applied (restart Safari)."
