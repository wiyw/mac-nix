#!/usr/bin/env bash
# Snapshot the machine's portable state as JSON.
# Usage: scripts/inventory.sh [output.json]
set -euo pipefail

out="${1:-inventory.json}"

json_list() { jq -R -s 'split("\n") | map(select(length > 0))'; }

brew_leaves=$(brew leaves 2>/dev/null | json_list)
brew_casks=$(brew list --cask 2>/dev/null | json_list)
brew_taps=$(brew tap 2>/dev/null | json_list)
brew_services=$(brew services list 2>/dev/null | tail -n +2 | awk '{print $1}' | json_list)

apps=$(ls /Applications 2>/dev/null | sed 's/\.app$//' | json_list)
user_apps=$(ls "$HOME/Applications" 2>/dev/null | sed 's/\.app$//' | json_list)

config_entries=$(ls "$HOME/.config" 2>/dev/null | json_list)

home_dotfiles=$(
  ls -A "$HOME" |
    grep '^\.' |
    grep -vE '^\.(cache|local|npm|bun|cargo|rustup|oh-my-zsh|Trash|homebrew|hermes|ollama|orbstack|docker|kube|DS_Store|CFUserTextEncoding|zcompdump.*|zsh_history|zsh_sessions|viminfo)$' |
    json_list
)

login_items=$(
  osascript -e 'tell application "System Events" to get the path of every login item' 2>/dev/null |
    tr ',' '\n' | sed 's/^ *//' | grep -v '^missing value$' | json_list
)

launch_agents=$(ls "$HOME/Library/LaunchAgents" 2>/dev/null | json_list)

npm_global=$({ npm ls -g --depth=0 2>/dev/null || true; } | tail -n +2 | sed -E 's/.*── //' | json_list)
cargo_bins=$({ ls "$HOME/.cargo/bin" 2>/dev/null || true; } | json_list)
go_bins=$({ ls "$HOME/go/bin" 2>/dev/null || true; } | json_list)
local_bin=$({ ls "$HOME/.local/bin" 2>/dev/null || true; } | json_list)
pipx_tools=$({ pipx list --short 2>/dev/null || true; } | awk '{print $1}' | json_list)

jq -n \
  --arg host "$(scutil --get LocalHostName)" \
  --arg user "$(whoami)" \
  --arg macos "$(sw_vers -productVersion)" \
  --arg macos_build "$(sw_vers -buildVersion)" \
  --arg arch "$(uname -m)" \
  --argjson brew_leaves "$brew_leaves" \
  --argjson brew_casks "$brew_casks" \
  --argjson brew_taps "$brew_taps" \
  --argjson brew_services "$brew_services" \
  --argjson apps "$apps" \
  --argjson user_apps "$user_apps" \
  --argjson config_entries "$config_entries" \
  --argjson home_dotfiles "$home_dotfiles" \
  --argjson login_items "$login_items" \
  --argjson launch_agents "$launch_agents" \
  --argjson npm_global "$npm_global" \
  --argjson cargo_bins "$cargo_bins" \
  --argjson go_bins "$go_bins" \
  --argjson local_bin "$local_bin" \
  --argjson pipx_tools "$pipx_tools" \
  '{
    machine: { host: $host, user: $user, macos: $macos, macos_build: $macos_build, arch: $arch },
    brew_leaves: $brew_leaves,
    brew_casks: $brew_casks,
    brew_taps: $brew_taps,
    brew_services: $brew_services,
    apps: $apps,
    user_apps: $user_apps,
    config_entries: $config_entries,
    home_dotfiles: $home_dotfiles,
    login_items: $login_items,
    launch_agents: $launch_agents,
    npm_global: $npm_global,
    cargo_bins: $cargo_bins,
    go_bins: $go_bins,
    local_bin: $local_bin,
    pipx_tools: $pipx_tools
  }' >"$out"

echo "inventory written to $out"
