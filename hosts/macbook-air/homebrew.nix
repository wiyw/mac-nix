{ ... }:
{
  homebrew = {
    enable = true;
    prefix = "/opt/homebrew";

    taps = [
      "0xcub3/wblock"
      "anomalyco/tap"
      "appleblox/repo"
      "bengerthelorf/tap"
      "buo/cask-upgrade"
      "camguillory/tap"
      "d235j/ios-restore-tools"
      "daniyalmaster693/casks"
      "felixkratz/formulae"
      "gauthierpiarrette/highball"
      "gromgit/fuse"
      "hovancik/stretchly"
      "ismatbabirli/pelmet"
      "macos-fuse-t/cask"
      "momenbasel/phosphor"
      "mrrockysl/muro"
      "pikachuexe/freetube"
      "playcover/playcover"
      "sikarugir-app/sikarugir"
      "th0jensen/fff-gpui"
      "zqxwce/tap"
    ];

    # Only what cannot be ported to Nix: GUI apps, vendor taps and
    # system-integration services. Everything else lives in Nix.
    brews = [
      "anomalyco/tap/opencode"
      "arm-none-eabi-gcc"
      "blueutil"
      "cava"
      "fabric-installer"
      "ios-deploy"
      "ipatool"
      "ipsw"
      "keystone"
      "ldid"
      "lsusb"
      "macmon"
      "mole"
      "qdl"
      "rust"
      {
        name = "felixkratz/formulae/sketchybar";
        restart_service = "changed";
      }
      "swiftformat"
      "tailcat"
      "tailscale"
    ];

    casks = [
      "affinity"
      "android-platform-tools"
      "anki"
      "appcleaner"
      "appleblox"
      "artcraft"
      "audacity"
      "audio-priority-bar"
      "blackhole-2ch"
      "brave-browser"
      "font-fira-code-nerd-font"
      "font-silkscreen"
      "font-spleen"
      "fuse-t"
      "ghostty"
      "github"
      "godot"
      "google-drive"
      "google-gemini"
      "highball"
      "iina"
      "iterm2"
      "keka"
      "kekaexternalhelper"
      "keyclu"
      "macpacker"
      "macusb"
      "modrinth"
      "musescore"
      "mx-power-gadget"
      "ngrok"
      "obs"
      "obsidian"
      "orbstack"
      "osu"
      "phosphor"
      "picview"
      "playcover-nightly"
      "rex-app"
      "roblox"
      "royal-tsx"
      "sikarugir"
      "spotify"
      "steam"
      "temurin@25"
      "thaw@beta"
      "ubersicht"
      "utm"
      "vesktop"
      "vorssaint"
      "whatcable"
      "zed"
      "zotero"
    ];

    onActivation = {
      autoUpdate = false;
      # First switch keeps everything: nothing is removed until the port is
      # proven. Tighten to "uninstall" later, deliberately.
      cleanup = "none";
    };
  };
}
