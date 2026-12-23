# mac-nix

![mac-nix](docs/screenshots/cover.png)

Declarative macOS setup for one machine - a MacBook Air (Apple Silicon,
macOS 27.3, user `greyson`) - with nix-darwin, home-manager and
nix-homebrew, wearing a **Tokyo Night "Deep Space"** rice.

Everything that can be declared lives in this repo: system defaults, CLI
tools, shell, dotfiles, the menu bar, the window manager, the desktop
widgets and the lock screen. GUI apps that cannot be packaged stay in
Homebrew, but even the Homebrew installation itself is Nix-managed.

## Stack

| Input | Role |
| --- | --- |
| `nixpkgs` (`nixos-26.11`) | package set |
| `nix-darwin` (`nix-darwin-26.11`) | macOS system config |
| `home-manager` (`release-26.11`) | user packages + dotfiles |
| `nix-homebrew` | manages the Homebrew install itself |

Nix is Determinate Nix; it owns the daemon and `/etc/nix/nix.conf`, so
`nix.enable = false` in `hosts/macbook-air/system.nix`.

## Quick start

```sh
# 1. install Nix once (not automated here)
curl --proto '=https' --tlsv1.2 -sSf https://install.determinate.systems/nix | sh -s -- install

# 2. pin inputs
nix flake lock

# 3. static checks + build (no system changes)
scripts/verify.sh
nix build .#darwinConfigurations.Greysons-MacBook-Air.system

# 4. apply (asks for sudo)
sudo ./result/sw/bin/darwin-rebuild switch --flake .#Greysons-MacBook-Air
```

Roll back with `darwin-rebuild --rollback`. home-manager keeps its own
generations and backs up replaced files as `*.hm-backup`.

## Repo map

```
flake.nix                  inputs + darwinConfigurations.Greysons-MacBook-Air
hosts/macbook-air/
  default.nix              imports
  nix-homebrew.nix         Nix-managed Homebrew (autoMigrate of /opt/homebrew)
  system.nix               macOS defaults, PAM, power, firewall, activation
  homebrew.nix             taps, casks and formulae that cannot live in Nix
home/
  greyson.nix              home-manager entry point
  zsh.nix  git.nix         shell + git
  packages.nix             CLI tools moved from Homebrew to Nix
  dotfiles.nix  rice.nix   declared configs + rice configs
  dotfiles/                copied configs (nvim, zed, opencode, ...)
  rice/                    sketchybar, aerospace, ghostty, uebersicht,
                           fastfetch, vesktop, screensaver, lockscreen
scripts/
  inventory.sh             snapshot the machine -> inventory.json
  verify.sh                triple-check (see below)
  build-screensaver.sh     build + install Deep Space.saver
  gen-lockscreen.py        generate Tokyo Night wallpapers
  login-items.sh           recreate login items on a fresh machine
  fix-wallpaper.py         repair the wallpaper store after app removals
wallpapers/                generated Tokyo Night space images
inventory.json             committed machine snapshot
migration-map.json         every machine item -> where it went
design.md                  rice design notes
INVENTORY.md               human-readable inventory
AGENTS.md                  notes for AI agents working here
docs/keybindings.md        every shortcut the rice adds
```

## What is managed where

- **Nix / home-manager**: CLI tools with working nixpkgs builds, zsh +
  starship, git, and the dotfiles under `home/dotfiles` and `home/rice`.
- **Nix / nix-darwin**: host name, users, Touch ID for sudo, dock, finder,
  trackpad, clock, window-manager defaults, screen capture, sleep timers,
  application firewall, require-password, and activation scripts
  (lock-screen art, screen saver module, wallpaper repair).
- **nix-homebrew + Homebrew**: the brew installation, its taps, GUI casks,
  and formulae without a usable Nix build (opencode, cava, tailscale,
  arm-none-eabi-gcc, ... see `homebrew.nix`).
- **Not managed**: `/Applications` apps installed by hand or App Store,
  secrets (`~/.ssh`, `~/.config/gh`), app-managed settings (Raycast,
  iTerm2 leftovers), global language toolchains in `~/.cargo/bin`,
  `~/go/bin`, `~/.local/bin`, and login items (macOS state - recreate with
  `scripts/login-items.sh` if needed).

## The rice

Design notes and the full spec live in [`design.md`](design.md).

| Layer | Tool | Where |
| --- | --- | --- |
| Menu bar | SketchyBar | `home/rice/sketchybar/` |
| Window manager | AeroSpace | `home/rice/aerospace/` |
| Desktop widgets | Übersicht | `home/rice/uebersicht/widgets/` |
| Terminal | Ghostty / Rex | `home/rice/ghostty/config` |
| Prompt | Starship | `home/starship.toml` |
| Fetch card | fastfetch | `home/rice/fastfetch/` |
| Editor | Zed + LazyVim | `home/dotfiles/zed`, `home/dotfiles/nvim` |
| Discord | Vesktop/Vencord theme | `home/rice/vesktop/` |
| Lock screen | custom `Deep Space.saver` | `home/rice/screensaver/` |

## Screenshots

![desktop](docs/screenshots/desktop.png)

| | |
| --- | --- |
| ![cheat sheet](docs/screenshots/bar-cheatsheet.png) | ![control panel](docs/screenshots/control-panel.png) |
| ![launcher](docs/screenshots/launcher.png) | ![menu bar apps](docs/screenshots/menu-bar-apps.png) |
| ![music popup](docs/screenshots/music-popup.png) | ![bar right side](docs/screenshots/bar-right.png) |

Bar, in one line: moon sigil, AeroSpace workspaces, front app, rocket
launcher and a scrolling now-playing on the left; a weather readout, the
`ALL` menu (every third-party menu bar app), control panel, volume,
Wi-Fi, battery and clock on the right. Every popup closes when focus
leaves, and only one is open at a time. Shortcuts are listed in
[`docs/keybindings.md`](docs/keybindings.md).

Desktop widgets: the animated pixel-art space scene (full screen), a
system HUD, a month calendar, a weather card, a now-playing card and a
big pixel clock.

## Customization

- **Palette**: `home/rice/sketchybar/colors.sh` (ARGB hex), the `PALETTE`
  table in the Übersicht widgets, and `home/rice/ghostty/config`.
- **Add a brew app**: add the cask to `hosts/macbook-air/homebrew.nix`.
- **Add a Nix package**: add it to `home/packages.nix`; if it is not in the
  inventory, also list it under `additions` in `migration-map.json`.
- **Add a widget**: drop a folder with `index.jsx` under
  `home/rice/uebersicht/widgets/` and wire it in `home/rice.nix`.
- **Wallpapers**: `python3 scripts/gen-lockscreen.py <seed> <out.png>`, or
  cycle the ones in `wallpapers/` from System Settings.
- **Keybindings**: `home/rice/aerospace/aerospace.toml`.
- **Turn the rice off/on**: `rice off` / `rice on` (bar hidden, quiet mode,
  borders off) - no app is quit; see `docs/keybindings.md`.

## Verification

`scripts/verify.sh` is the triple-check, and it fails whenever the machine
drifts from the repo - that is its job:

1. regenerates the inventory and diffs it against `inventory.json`;
2. every brew formula has a migration target, every cask and tap is declared;
3. every migration target exists in the Nix source (and vice versa);
4. every `~/.config` entry, login item and launch agent is classified.

When it fails, reconcile instead of suppressing: re-run
`scripts/inventory.sh inventory.json`, then update `migration-map.json`
(and `homebrew.nix` for brew items). `managed:` classifications are
allowed to not exist yet on a machine that has not switched.

## Troubleshooting

- **Wi-Fi name shows `WIFI`**: macOS hides the SSID from CLI tools without
  Location permission. Not a bug.
- **SketchyBar invisible**: colors must be ARGB (`0xAARRGGBB`); `#rrggbb`
  renders transparent.
- **Native menu bar overlapping**: the native bar auto-hides
  (`_HIHideMenuBar`); it reappears while the pointer is at the top edge.
- **Bluetooth/Spotify/Activity Monitor prompts**: the sketchybar daemon asks
  once for each; approve from the machine owner account.
- **A widget does not render**: widgets stack by DOM order; panels carry an
  explicit `z-index` above the space canvas. Übersicht logs nothing for
  silent JSX failures, so test the widget's command by hand first.
- **`__HM_ZSH_SESS_VARS_SOURCED` / odd zsh warnings**: an old terminal
  session still carries the pre-port environment; open a new one.

## Credits

Rice inspiration: `m4xshen/dotfiles`, `hbthen3rd/dotfiles-archived`,
`deniserdogan/dotfiles`, `matthart1983/cyberdeck`. Palette:
[Tokyo Night](https://github.com/folke/tokyonight.nvim) by folke. Icons:
Nerd Fonts. Pixel type: Silkscreen (Jason Kottke).
