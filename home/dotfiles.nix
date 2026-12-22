{ ... }:
{
  home.file = {
    ".config/nvim".source = ./dotfiles/nvim;

    ".config/opencode/opencode.jsonc".source = ./dotfiles/opencode/opencode.jsonc;

    ".config/zed/settings.json".source = ./dotfiles/zed/settings.json;
    ".config/zed/keymap.json".source = ./dotfiles/zed/keymap.json;
    ".config/zed/tasks.json".source = ./dotfiles/zed/tasks.json;

    ".config/fff-gpui/config.toml".source = ./dotfiles/fff-gpui/config.toml;
    ".config/spicetify/config-xpui.ini".source = ./dotfiles/spicetify/config-xpui.ini;
  };
}
