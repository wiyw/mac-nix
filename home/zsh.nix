{ ... }:
{
  programs.zsh = {
    enable = true;
    enableCompletion = true;
    autosuggestion.enable = true;
    syntaxHighlighting.enable = true;

    history = {
      size = 100000;
      save = 100000;
      ignoreDups = true;
      ignoreAllDups = true;
      share = true;
      extended = true;
    };

    shellAliases = {
      ls = "eza --icons=always --git";
      ll = "eza -lh --icons=always --git";
      la = "eza -aH --icons=always --git";
      tree = "eza --tree --icons=always";
      orchestra = "python3 /Users/greyson/Desktop/orchestrator/orchestra.py";
      unoq = ''adb shell -t "export TERM=xterm-256color; exec runuser -l dev -c /bin/bash"'';
    };

    profileExtra = ''
      # Homebrew comes AFTER the Nix profile so Nix-managed tools win.
      export HOMEBREW_PREFIX="/opt/homebrew"
      export HOMEBREW_CELLAR="/opt/homebrew/Cellar"
      export HOMEBREW_REPOSITORY="/opt/homebrew"
      export PATH="$PATH:/opt/homebrew/bin:/opt/homebrew/sbin"
      export MANPATH="/opt/homebrew/share/man:$MANPATH"
      export INFOPATH="/opt/homebrew/share/info:$INFOPATH"

      export THEOS="$HOME/theos"
      export PATH="$HOME/.local/bin:$HOME/.cargo/bin:$HOME/go/bin:$HOME/Library/Python/3.9/bin:$PATH"

      # OrbStack integration
      source ~/.orbstack/shell/init.zsh 2>/dev/null || true
    '';

    initContent = ''
      # uv shell completion hooks
      if command -v uv >/dev/null 2>&1; then
        eval "$(uv generate-shell-completion zsh)"
      fi

      export GITHUB_TOKEN="$(gh auth token 2>/dev/null)"

      # Quietly spin up the Uno Q background USB tracker if not already alive
      if [ -x "$HOME/.unoq-automount.sh" ] && ! pgrep -f "unoq-automount.sh" > /dev/null; then
        "$HOME/.unoq-automount.sh" > /dev/null 2>&1 &
      fi
    '';
  };

  programs.starship = {
    enable = true;
    settings = builtins.fromTOML (builtins.readFile ./starship.toml);
  };

  programs.fzf = {
    enable = true;
    enableZshIntegration = true;
  };

  programs.zoxide = {
    enable = true;
    enableZshIntegration = true;
  };
}
