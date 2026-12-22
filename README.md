# mac-nix

Declarative macOS setup for **Greyson's MacBook Air** (Apple Silicon, macOS 27.3):
nix-darwin + home-manager + nix-homebrew.

## Layout

| Path | Purpose |
| --- | --- |
| `flake.nix` | Inputs (nixpkgs 26.11, nix-darwin 26.11, home-manager 26.11, nix-homebrew) |
| `hosts/macbook-air/default.nix` | Host entry point |
| `hosts/macbook-air/nix-homebrew.nix` | Nix-managed Homebrew installation |
| `hosts/macbook-air/system.nix` | macOS defaults, login items, PAM, power, firewall |
| `hosts/macbook-air/homebrew.nix` | Brew taps, formulae and casks that cannot live in Nix |
| `home/greyson.nix` | home-manager entry point |
| `home/zsh.nix` | Modern zsh (starship, autosuggestions, fast-syntax-highlighting) |
| `home/git.nix` | Git identity, credential helper, LFS |
| `home/packages.nix` | CLI tools moved from Homebrew to Nix |
| `home/dotfiles.nix` | Declared app configs |
| `home/dotfiles/` | The actual config files (nvim, opencode, zed, ...) |
| `migration-map.json` | Every machine item -> where it went |
| `inventory.json` | Snapshot of the machine the port was built from |
| `scripts/inventory.sh` | Regenerates the snapshot |
| `scripts/verify.sh` | Triple-check (see below) |

## Where things live

- **Nix / home-manager** - all CLI tools that have working nixpkgs builds, the shell,
  git, and the dotfiles in `home/dotfiles/`.
- **Nix / nix-darwin** - macOS defaults (dock, finder, trackpad, clock, window manager,
  screen capture), login items, Touch ID sudo, sleep timers, firewall, host name.
- **nix-homebrew + Homebrew** - the Homebrew installation itself is Nix-managed
  (`autoMigrate` adopts the existing `/opt/homebrew` prefix), and brew still installs
  GUI casks plus formulae that have no usable Nix build (see `homebrew.nix`).
- **Not managed** - App Store / manually installed apps in `/Applications`, secrets
  (`~/.ssh` keys, `gh` credentials), app-managed settings (Raycast, iTerm2), global
  language toolchains (`~/.cargo/bin`, `~/go/bin`, `~/.local/bin`), and the wallpaper.

## Verification gate

Nothing on the machine has been changed yet. Do not switch until all three gates pass:

1. **Static triple-check** (works right now):
   ```sh
   scripts/verify.sh
   ```
   It checks: live machine == `inventory.json`; every brew formula/cask/tap is mapped;
   every mapping target exists in the Nix source; every Nix package traces back to an
   inventory item; every `~/.config` entry, login item and launch agent is classified.

2. **Lock inputs**:
   ```sh
   nix flake lock
   ```

3. **Evaluate + build without touching the system**:
   ```sh
   nix build .#darwinConfigurations.Greysons-MacBook-Air.system
   ```
   This catches every Nix syntax error, bad option name and broken package before
   anything is applied.

## Install

1. Install Determinate Nix (not installed on this machine yet):
   ```sh
   curl --proto '=https' --tlsv1.2 -sSf https://install.determinate.systems/nix | sh -s -- install
   ```
2. Run the three gates above.
3. Switch:
   ```sh
   ./result/sw/bin/darwin-rebuild switch --flake .#Greysons-MacBook-Air
   ```
   (or `nix run nix-darwin -- switch --flake .#Greysons-MacBook-Air`)

## Notes and rollback

- First switch rewrites Homebrew's own git repository (installed packages are kept)
  because nix-homebrew takes over `/opt/homebrew`.
- `homebrew.onActivation.cleanup = "none"`: nothing is uninstalled from brew by this
  config yet. Tighten to `"uninstall"` only once the port is proven.
- home-manager backs up replaced files as `*.hm-backup` (e.g. `~/.zshrc.hm-backup`).
- Roll back with `darwin-rebuild --rollback`; home-manager has its own generations too.
- The login shell stays `/bin/zsh`; the shell config is what changes.
