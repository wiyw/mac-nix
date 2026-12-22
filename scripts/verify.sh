#!/usr/bin/env bash
# Triple-check that the port covers everything on the machine:
#   1. the live machine still matches the committed inventory snapshot
#   2. every brew formula, cask, tap has a migration target
#   3. every migration target actually exists in the Nix source
#   4. every Nix package traces back to an inventory item (no drift)
#   5. every ~/.config entry, login item and launch agent is classified
set -euo pipefail
cd "$(dirname "$0")/.."

fail=0
err() { printf 'MISSING: %s\n' "$*" >&2; fail=1; }

command -v jq >/dev/null || { echo "jq is required" >&2; exit 1; }
[ -f inventory.json ] || { echo "inventory.json not found; run scripts/inventory.sh" >&2; exit 1; }

# 1. live machine vs committed snapshot -------------------------------------
tmp=$(mktemp)
scripts/inventory.sh "$tmp" >/dev/null
if ! diff -u inventory.json "$tmp" >/dev/null; then
  echo "!! the live machine differs from inventory.json:" >&2
  diff -u inventory.json "$tmp" >&2 || true
  fail=1
fi
rm -f "$tmp"

# 2 + 3. brew formulae ------------------------------------------------------
while IFS= read -r f; do
  t=$(jq -r --arg f "$f" '.brews[$f] // empty' migration-map.json)
  if [ -z "$t" ]; then
    err "brew formula not mapped: $f"
    continue
  fi
  case "$t" in
    brew)
      grep -qF "\"$f\"" hosts/macbook-air/homebrew.nix ||
        err "mapped to brew but not declared in homebrew.nix: $f"
      ;;
    nix:*)
      attr=${t#nix:}
      grep -qE "^[[:space:]]*$attr([[:space:]]|$)" home/packages.nix ||
        err "mapped to nix:$attr but missing from home/packages.nix (for $f)"
      ;;
    hm:*)
      target=${t#hm:}
      grep -rqF "$target" home/*.nix ||
        err "mapped to hm:$target but not configured (for $f)"
      ;;
    *)
      err "unknown migration target '$t' for $f"
      ;;
  esac
done < <(jq -r '.brew_leaves[]' inventory.json)

# casks stay in Homebrew, but every one must be declared --------------------
while IFS= read -r c; do
  grep -qF "\"$c\"" hosts/macbook-air/homebrew.nix ||
    err "cask not declared in homebrew.nix: $c"
done < <(jq -r '.brew_casks[]' inventory.json)

# taps ---------------------------------------------------------------------
while IFS= read -r t; do
  grep -qF "\"$t\"" hosts/macbook-air/homebrew.nix ||
    err "tap not declared in homebrew.nix: $t"
done < <(jq -r '.brew_taps[]' inventory.json)

# no stale entries: every mapped formula/config must still exist ------------
while IFS= read -r f; do
  jq -e --arg f "$f" '.brew_leaves | index($f)' inventory.json >/dev/null ||
    err "migration-map lists a formula that is no longer installed: $f"
done < <(jq -r '.brews | keys[]' migration-map.json)

while IFS= read -r d; do
  v=$(jq -r --arg d "$d" '.dotfiles[$d]' migration-map.json)
  # "managed:" entries may not exist yet on a machine that has not switched.
  case "$v" in managed:*) continue ;; esac
  jq -e --arg d "$d" '.config_entries | index($d)' inventory.json >/dev/null ||
    err "migration-map classifies a ~/.config entry that no longer exists: $d"
done < <(jq -r '.dotfiles | keys[]' migration-map.json)

# 4. no phantom Nix packages ----------------------------------------------
declared=$(grep -oE '^[[:space:]]+[A-Za-z0-9_.+-]+$' home/packages.nix | tr -d ' ' | sort -u)
mapped=$(jq -r '.brews[] | select(startswith("nix:")) | sub("^nix:"; "")' migration-map.json | sort -u)
while IFS= read -r p; do
  if ! printf '%s\n' "$mapped" | grep -qx "$p"; then
    jq -e --arg p "$p" '.additions[$p]' migration-map.json >/dev/null ||
      err "package in packages.nix has no inventory origin: $p"
  fi
done < <(printf '%s\n' "$declared")
while IFS= read -r p; do
  printf '%s\n' "$declared" | grep -qx "$p" ||
    err "inventory maps to a package that is not in packages.nix: $p"
done < <(printf '%s\n' "$mapped")
while IFS= read -r a; do
  printf '%s\n' "$declared" | grep -qx "$a" ||
    err "declared addition is not in packages.nix: $a"
done < <(jq -r '.additions | keys[]' migration-map.json)

# 5. config entries, login items, launch agents ----------------------------
while IFS= read -r d; do
  v=$(jq -r --arg d "$d" '.dotfiles[$d] // empty' migration-map.json)
  [ -n "$v" ] || err "~/.config/$d is not classified in migration-map.json"
done < <(jq -r '.config_entries[]' inventory.json)

while IFS= read -r i; do
  jq -e --arg i "$i" '.login_items[$i]' migration-map.json >/dev/null ||
    err "login item not classified: $i"
done < <(jq -r '.login_items[]' inventory.json)

while IFS= read -r a; do
  jq -e --arg a "$a" '.launch_agents[$a]' migration-map.json >/dev/null ||
    err "launch agent not classified: $a"
done < <(jq -r '.launch_agents[]' inventory.json)

# summary ------------------------------------------------------------------
if [ "$fail" -ne 0 ]; then
  echo ""
  echo "TRIPLE-CHECK FAILED"
  exit 1
fi

echo "TRIPLE-CHECK OK"
printf '  brew formulae: %s\n' "$(jq '.brew_leaves | length' inventory.json)"
printf '  brew casks:    %s\n' "$(jq '.brew_casks | length' inventory.json)"
printf '  brew taps:     %s\n' "$(jq '.brew_taps | length' inventory.json)"
printf '  nix packages:  %s\n' "$(printf '%s\n' "$declared" | wc -l | tr -d ' ')"
printf '  config entries:%s\n' "$(jq '.config_entries | length' inventory.json)"
printf '  login items:   %s\n' "$(jq '.login_items | length' inventory.json)"
printf '  launch agents: %s\n' "$(jq '.launch_agents | length' inventory.json)"
