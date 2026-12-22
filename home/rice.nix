{ ... }:
{
  home.file = {
    # Ghostty and Rex both read this.
    ".config/ghostty/config".source = ./rice/ghostty/config;

    ".config/sketchybar".source = ./rice/sketchybar;

    ".config/aerospace/aerospace.toml".source = ./rice/aerospace/aerospace.toml;

    "Library/Application Support/Übersicht/widgets/space".source = ./rice/uebersicht/widgets/space;
  };
}
