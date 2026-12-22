# Machine inventory

Snapshot of `/Users/greyson`'s MacBook Air taken while building this port.
`inventory.json` is the machine-readable version (regenerate with
`scripts/inventory.sh`; `scripts/verify.sh` fails if the machine drifts from it).

## Machine

- Host: `Greysons-MacBook-Air` (computer name "Greyson's MacBook Air")
- User: `greyson`, shell `/bin/zsh`
- macOS 27.3 (build 26C62), arm64
- Homebrew at `/opt/homebrew` (Homebrew 7.0.22)
- Nix: not installed at snapshot time

## Homebrew -> Nix

73 leaves. 51 became Nix packages (`home/packages.nix`), 5 became home-manager
modules (fzf, starship, zoxide, zsh-autosuggestions, zsh-syntax-highlighting),
17 stay in Homebrew (`hosts/macbook-air/homebrew.nix`) because there is no usable
Nix build: `anomalyco/tap/opencode`, `arm-none-eabi-gcc`, `cava`,
`fabric-installer`, `ios-deploy`, `ipatool`, `ipsw`, `keystone`, `ldid`, `lsusb`,
`macmon`, `mole`, `qdl`, `rust`, `swiftformat`, `tailcat`, `tailscale`.

Known renames are recorded in `migration-map.json` (e.g. `git-delta` -> `delta`,
`vips` -> `libvips`, `make` -> `gnumake`, `node` -> `nodejs`, `python@3.14` -> `python3`).

## Homebrew casks (stay in Homebrew)

All 50 casks are declared in `homebrew.nix`: affinity, android-platform-tools,
anki, appcleaner, appleblox, artcraft, audacity, audio-priority-bar, blackhole-2ch,
brave-browser, font-fira-code-nerd-font, fuse-t, ghostty, github, godot, google-drive,
google-gemini, highball, iina, iterm2, keka, kekaexternalhelper, keyclu, macpacker,
macusb, modrinth, muro, musescore, mx-power-gadget, ngrok, obs, obsidian, orbstack,
osu, phosphor, picview, playcover-nightly, roblox, royal-tsx, sikarugir, spotify,
steam, temurin@25, thaw@beta, utm, vesktop, vorssaint, whatcable, zed, zotero.

21 taps are declared as well.

## Dotfiles

Managed by home-manager:

| Path | Goes to |
| --- | --- |
| `~/.zshrc`, `~/.zprofile` | `home/zsh.nix` (oh-my-zsh + powerlevel10k retired) |
| `~/.gitconfig` | `home/git.nix` |
| `~/.config/nvim` | `home/dotfiles/nvim` |
| `~/.config/opencode/opencode.jsonc` | `home/dotfiles/opencode` |
| `~/.config/zed/{settings,keymap,tasks}.json` | `home/dotfiles/zed` |
| `~/.config/fff-gpui/config.toml` | `home/dotfiles/fff-gpui` |
| `~/.config/spicetify/config-xpui.ini` | `home/dotfiles/spicetify` |

Deliberately unmanaged (recorded in `migration-map.json`): `~/.config/gh`
(contains credentials), `raycast` and `iterm2` (app-managed), tool state
(`browser-harness`, `configstore`, `fex-emu`, `htop`, `menus`, `nxlaunch`,
`rizin`), `~/.ssh` (private keys), `~/.p10k.zsh` and `~/.oh-my-zsh` (retired).

## Login items and launch agents

- 12 login items ported to `environment.loginItems` in `system.nix`
  (Google Drive, AudioPriorityBar, Muro, Spacify, Glimmik, OrbStack, Thaw,
  KeyClu, MaCursor, Vorssaint, vesktop, Glorious Core).
- 5 launch agents: 4 are installed by their apps (AppleBlox, Steam, Console,
  Sideloadly) and stay unmanaged; `sh.brew.borders.plist` is a leftover from
  the already-uninstalled `borders` formula.

## macOS settings captured

Dark mode, 24-hour clock, en-US, dock (autohide, magnification, tile 23, all 24 app
tiles and the Downloads stack), Finder (all files, path bar, icon view, no desktop
icons), clock (seconds, weekday), screen capture (display, file), window manager
(desktop icons hidden), trackpad gestures, sleep/display timers for battery and AC,
application firewall on, Touch ID for sudo.

Not ported: wallpaper, keyboard input sources (U.S. default anyway), menu bar
extras arrangement, Mission Control space layout, per-app window states.

## Global tool installs (left on disk, not package-managed)

- cargo: cargo-cache, cargo-sweep, codemux, just, zword, zword-bench,
  zword-capsule, zword-mcp, zword-protogen, zword-release
- go: ipadecrypt
- npm global: omniroute
- pipx: cyan
- `~/.local/bin`: cgen, cyan, geohunt, hermes, hermes-acp, hermes-agent,
  highball, iopaint, ipapatch, palera1n, python3.11, python3.13, spotdl

## /Applications (not managed)

Xcode, DaVinci Resolve, Horizon, Rex, nxLaunch, NxNative, vphone-launchpad,
Our Free Model, Hermes, Ollama, Google Chrome, Canva, Discord Quest Helper,
PlayCover, TestFlight and various games/tools installed by hand or App Store.
`mas` is not installed, so App Store apps are not automated.
