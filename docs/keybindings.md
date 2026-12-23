# Keybindings

`alt` in AeroSpace's config means **Option (⌥)** on a Mac keyboard.

## Window manager (AeroSpace)

| Keys | Action |
| --- | --- |
| `⌥ h` / `j` / `k` / `l` | focus left / down / up / right |
| `⌥ shift h` / `j` / `k` / `l` | move window left / down / up / right |
| `⌥ /` | cycle layout (tiles -> horizontal -> vertical) |
| `⌥ ,` | accordion layout |
| `⌥ -` / `⌥ =` | shrink / grow window |
| `⌥ 1` .. `⌥ 6` | switch workspace |
| `⌥ shift 1` .. `⌥ shift 6` | move window to workspace |
| `⌥ tab` | back-and-forth between workspaces |
| `⌥ shift q` | quiet mode (window-management keys off; `esc` returns) |
| `⌥ shift ;` then `r` / `esc` | service mode: reload config / leave |

## Rice control

`rice` turns the rice on/off without quitting anything:

| Command | Effect |
| --- | --- |
| `rice off` / `rice on` | hide/show the bar, quiet mode, borders off/on |
| `rice bar on\|off\|toggle` | SketchyBar visibility only |
| `rice wm on\|off` | AeroSpace main/quiet mode only |
| `rice borders on\|off` | JankyBorders width only |
| `rice status` | current state |

## Menu bar (SketchyBar)

| Where | Click | What |
| --- | --- | --- |
| `1`..`6` | left | switch AeroSpace workspace |
| rocket | left | app launcher popup |
| music note + track | left | music popup (transport + scrubber) |
| `ALL` | left | every running third-party menu bar app |
| sliders | left | control panel (see below) |
| weather | left | open Weather |
| volume | left | mute / unmute |
| Wi-Fi | left | open Wi-Fi settings |
| battery | left | open Battery settings |
| clock | left | open Calendar |

### Control panel

| Row | Click | Submenu |
| --- | --- | --- |
| Volume | opens | Mute / unmute, Volume up, Volume down, Sound settings |
| Wi-Fi | opens | Toggle Wi-Fi, Wi-Fi settings |
| Bluetooth | opens | Toggle Bluetooth, Bluetooth settings |
| Battery | opens | Battery settings |
| System | opens | Activity Monitor |
| Focus | opens | Toggle Focus (needs a `Toggle Focus` Shortcut), Focus settings |
| Music | opens | Play / pause, Next track, Previous track |
| Lock screen | acts | start the screen saver (locks) |
| Sleep | acts | sleep now |
| Back | in a submenu | return to the main view |

Popups close when the front app changes, and only one popup is open at a
time.

## Music popup

| Element | Click | What |
| --- | --- | --- |
| `|◀` | left | previous track |
| note | left | play / pause |
| `▶|` | left | next track |
| scrubber | click / drag | seek in the track |

## Terminal

Ghostty / Rex defaults; Option is sent as Alt (`macos-option-as-alt = true`),
which matters for readline and vim bindings.
