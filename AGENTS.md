# AGENTS.md

Declarative macOS setup for one machine (MacBook Air, arm64, user `greyson`,
host `Greysons-MacBook-Air`) using nix-darwin + home-manager + nix-homebrew,
plus a Tokyo Night "space" rice (SketchyBar, AeroSpace, Übersicht widgets).

## Verify before you claim anything works

Two gates, in this order. Never run a switch until both pass:

```sh
scripts/verify.sh
nix build .#darwinConfigurations.Greysons-MacBook-Air.system
```

- `scripts/verify.sh` regenerates a live inventory and diffs it against
  `inventory.json`, then cross-checks every brew formula, cask, tap,
  `~/.config` entry, login item and launch agent against
  `migration-map.json` and the Nix source. It fails whenever the machine
  drifted - that is its job, not a bug.
- The build gate is the only syntax/option/package check. It is slow.
- Do not run `darwin-rebuild switch` yourself: it needs sudo, which this
  session does not have. Hand the user the command:
  `sudo ./result/sw/bin/darwin-rebuild switch --flake .#Greysons-MacBook-Air`

## When verify.sh fails

The machine changed (package installed/removed, app uninstalled, config dir
created). Reconcile, don't suppress:

1. `scripts/inventory.sh inventory.json`
2. Update `migration-map.json`: new brew leaves need a target (`brew`,
   `nix:<attr>` or `hm:<option>`), new `~/.config` entries need a
   classification, removed ones must be deleted from the map.
3. If a brew item now stays in Homebrew, also declare it in
   `hosts/macbook-air/homebrew.nix`.
4. If a Nix package is new (not from the inventory), list it under
   `additions` in `migration-map.json`.

## Repo-specific gotchas

- **Flakes only see git-tracked files.** New dotfiles/widgets must be
  `git add`ed (or `git add -N`) before `nix build`, or evaluation fails with
  "Path ... is not tracked by Git".
- **Determinate Nix owns the daemon**: `nix.enable = false` in
  `hosts/macbook-air/system.nix`. Don't add `nix.settings`.
- **nix-darwin 26.11 renamed options**; the build gate catches them. Known
  ones: `homebrew.brewPrefix` -> `homebrew.prefix`, `programs.git.userName` /
  `extraConfig` -> `programs.git.settings`, `environment.loginItems` does
  not exist (login items are unmanaged macOS state; see
  `scripts/login-items.sh`).
- **`system.defaults.NSGlobalDomain` accepts only a fixed key list.**
  Arbitrary keys go to `CustomUserPreferences` or
  `".GlobalPreferences"` (which also has a fixed list).
- **SketchyBar colors must be ARGB hex (`0xAARRGGBB`).** `#rrggbb` is
  silently parsed as transparent (`0x0`) - the classic invisible-bar bug.
- **SketchyBar scripts run under launchd with a minimal PATH.** Every plugin
  must set PATH (they source `colors.sh`, which does).
- **SketchyBar scrolling** only animates text truncated by `label.max_chars`
  (not `label.width`), and any repeated `--set` restarts the animation
  (`music.sh` caches the label for this reason).
- **Right-side SketchyBar items stack right-to-left** in add order.
- **Sliders**: the fill renders only with `slider.background.*` for the track
  (an item background paints over it); clicks pass `$PERCENTAGE` to
  `click_script`, not `script`.
- **Nerd Font coverage is incomplete** (e.g. the Wi-Fi glyph U+F1EB is
  missing from FiraCode Nerd Font). Verify glyphs visually, don't assume.
- **Popups close on `front_app_switched`, but opening a popup fires it for
  SketchyBar itself** - the close handler must ignore `INFO=SketchyBar`.
- **Live dotfiles are home-manager symlinks into the nix store.** Never edit
  `~/.config/...` in place; edit the repo copy. Testing a SketchyBar config
  by running it from a fake `HOME` reconfigures the real daemon - reload the
  real config afterwards (`sketchybar --reload`).
- **Lock/login wallpaper**: login window uses
  `/Library/Caches/com.apple.desktop.admin.png` (needs sudo, set by an
  activation script). The lock screen lives in the wallpaper store
  `~/Library/Application Support/com.apple.wallpaper/Store/Index.plist`;
  `scripts/fix-wallpaper.py` documents the image-provider structure.
- **Never copy secrets into the repo**: `~/.ssh` keys and `~/.config/gh`
  credentials stay unmanaged.

## Handy tricks

- `screencapture -x -R<x>,<y>,<w>,<h> /tmp/shot.png` plus reading the image
  is how UI changes get verified here.
- `nix eval --raw .#darwinPackages.<pkg>.name` checks a nixpkgs attribute.
- Read nix-darwin option declarations from its store path instead of
  guessing: `nix flake archive --json | jq -r '.inputs["nix-darwin"].path'`.
- Rice design notes live in `design.md`; machine state in `INVENTORY.md`.
