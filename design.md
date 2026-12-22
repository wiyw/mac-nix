# Tokyo Night: Deep Space

Rice design for Greyson's MacBook Air. The whole machine is one scene: a
pixel-art deep-space viewport in Tokyo Night, from the desktop up to the bar.

## Concept

The desktop is the "viewport" - a low-resolution animated nebula with a black
hole, drawn pixel by pixel. The menu bar is the cockpit strip: thin, dark,
pixel type, a moon sigil and a twinkling star. The terminal is the console,
and every app that can be themed follows the same palette.

Inspired by the macOS rice community, in particular:

- `m4xshen/dotfiles` - SketchyBar + Yabai, Catppuccin
- `hbthen3rd/dotfiles-archived` - classic macOS rice stack
- `deniserdogan/dotfiles` - SketchyBar + JankyBorders + Ghostty
- `matthart1983/cyberdeck` - AeroSpace + SketchyBar + Ghostty (closest stack)

## Palette

Tokyo Night "night" variant, from folke/tokyonight.nvim.

| Token | Hex | SketchyBar (ARGB) | Use |
| --- | --- | --- | --- |
| bg | `#1a1b26` | `0xff1a1b26` | main surface |
| bg-deep | `#16161e` | `0xff16161e` | bar, sidebars |
| void | `#101014` | - | deepest shadows |
| fg | `#c0caf5` | `0xffc0caf5` | primary text |
| fg-dim | `#a9b1d6` | `0xffa9b1d6` | secondary text |
| blue | `#7aa2f7` | `0xff7aa2f7` | focus / selection |
| purple | `#bb9af7` | `0xffbb9af7` | chrome, sigils, border |
| cyan | `#7dcfff` | `0xff7dcfff` | network, links |
| green | `#9ece6a` | `0xff9ece6a` | ok / charging |
| yellow | `#e0af68` | `0xffe0af68` | warning, clock |
| red | `#f7768e` | `0xfff7768e` | critical |
| grey | `#414868` | `0xff414868` | disabled |

Rules: blue is always "where you are", purple is always "structure",
green/yellow/red only encode battery state.

## Typography

- **Silkscreen** (pixel) - bar labels, 10-12 pt.
- **FiraCode Nerd Font** - bar glyph icons, terminal, prompt.
- **Spleen** - installed as a spare pixel mono for future terminal use.
- System UI (SF Pro) is deliberately untouched.

## Layers

### 1. Desktop - Übersicht widget

`home/rice/uebersicht/widgets/space/index.jsx`

- Canvas rendered at `screen / 6` and upscaled with `image-rendering: pixelated`.
- 15 fps cap for a retro feel.
- Five drifting nebula blobs (purple, blue, cyan, pink) made of gaussian dust
  pixels, additively blended.
- Three parallax star layers drifting at different speeds, individual
  twinkle phases, occasional four-point sparkles.
- A ringed pixel planet with upper-left lighting, drifting slowly.
- Soft radial vignette to pull the eye to the centre.
- Black hole at (0.74 w, 0.56 h): rotating accretion disk (yellow -> pink ->
  purple -> blue by radius), cyan photon ring with a lensing arc, hard
  event horizon.

### 2. Bar - SketchyBar

`home/rice/sketchybar/`

- Top edge, 32 px tall, blurred `#16161e` at 80% opacity, 1 px purple hairline.
- The center stays empty for the physical notch and Vorssaint's Dynamic Island.
- Left: moon sigil, workspaces 1-6 (Silkscreen bold; focused = blue pill with
  dark text), front app name.
- Right, left-to-right: twinkling star, clock, battery, Wi-Fi, volume,
  control panel. (SketchyBar stacks right items right-to-left, so they are
  declared reversed.)
- Control panel: click the sliders glyph for a right-aligned popup with
  volume (click = mute), Wi-Fi power, Bluetooth power, battery time,
  CPU/mem, lock screen and sleep.
- The native menu bar auto-hides (`_HIHideMenuBar`); it only appears when the
  pointer touches the top edge.
- Clock: `Mon 21:15`, 10 s refresh. Music: now-playing line (copy 48 chars),
  click toggles playback, 2 s refresh. Battery: 120 s + on power change, colored.
  Wi-Fi: SSID, 30 s. Volume: on change.

### 3. Terminal - Ghostty and Rex

`home/rice/ghostty/config` - read by both Ghostty and Rex.

- Full Tokyo Night ANSI palette, FiraCode Nerd 14, 10 px padding,
  94% opacity, transparent titlebar, Option as Alt.

### 4. Prompt - Starship

`home/starship.toml` - short single-line prompt; ANSI colors follow the
terminal palette, so it is Tokyo Night automatically.

### 5. App accents

- Zed: Tokyo Night theme (already the user's choice).
- Neovim: LazyVim's default tokyonight.
- Vesktop: `home/rice/vesktop/tokyo-night.theme.css`.
- Spotify: left to spicetify Marketplace at runtime.

### 6. Window manager - AeroSpace

`home/rice/aerospace/aerospace.toml` - tiling, 8 px gaps, six workspaces
mirrored in the bar. `alt` in its config means Option (⌥) on a Mac keyboard.

## Motion

- Desktop: continuous, 15 fps.
- Bar: one twinkling glyph at 1 Hz.
- Nothing else animates - the workspace pills and clock are static between
  updates.

## File map

| File | Themes |
| --- | --- |
| `home/rice/uebersicht/widgets/space/index.jsx` | desktop |
| `home/rice/sketchybar/*` | menu bar |
| `home/rice/ghostty/config` | Ghostty + Rex |
| `home/rice/aerospace/aerospace.toml` | window management |
| `home/rice/vesktop/tokyo-night.theme.css` | Discord |
| `home/starship.toml` | shell prompt |
| `home/dotfiles/zed/settings.json` | editor |
| `home/dotfiles/nvim/` | Neovim |

## Non-goals

- No static wallpaper: the Übersicht widget is the wallpaper.
- No icon or cursor replacement (macOS makes that fragile).
- The native menu bar is auto-hidden, not removed.
