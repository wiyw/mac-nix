{ ... }:
{
  launchd.agents.uebersicht = {
    enable = true;
    config = {
      ProgramArguments = [ "/usr/bin/open" "-a" "Übersicht" ];
      RunAtLoad = true;
    };
  };

  home.file = {
    # rice on/off/status - control the rice without quitting anything
    ".local/bin/rice".source = ./rice/rice.sh;
    # Ghostty and Rex both read this.
    ".config/ghostty/config".source = ./rice/ghostty/config;

    ".config/sketchybar".source = ./rice/sketchybar;

    ".config/aerospace/aerospace.toml".source = ./rice/aerospace/aerospace.toml;

    "Library/Application Support/Übersicht/widgets/space".source = ./rice/uebersicht/widgets/space;
    "Library/Application Support/Übersicht/widgets/hud".source = ./rice/uebersicht/widgets/hud;
    "Library/Application Support/Übersicht/widgets/calendar".source = ./rice/uebersicht/widgets/calendar;
    "Library/Application Support/Übersicht/widgets/weather".source = ./rice/uebersicht/widgets/weather;
    "Library/Application Support/Übersicht/widgets/music".source = ./rice/uebersicht/widgets/music;
    "Library/Application Support/Übersicht/widgets/clock".source = ./rice/uebersicht/widgets/clock;

    ".config/fastfetch/config.jsonc".source = ./rice/fastfetch/config.jsonc;

    ".config/safari/pixel-space.css".source = ./rice/safari/pixel-space.css;

    # Theme file only - enabling it is a one-time in-app toggle.
    "Library/Application Support/vesktop/themes/tokyo-night.theme.css".source = ./rice/vesktop/tokyo-night.theme.css;
  };
}
