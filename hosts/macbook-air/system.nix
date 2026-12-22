{ user, ... }:
{
  nixpkgs.hostPlatform = "aarch64-darwin";
  system.stateVersion = 7;

  # Determinate Nix owns the daemon and /etc/nix/nix.conf on this machine.
  nix.enable = false;

  system.primaryUser = user;

  users.users.${user} = {
    name = user;
    home = "/Users/${user}";
  };

  networking = {
    computerName = "Greyson’s MacBook Air";
    hostName = "Greysons-MacBook-Air";
    localHostName = "Greysons-MacBook-Air";
  };

  security.pam.services.sudo_local.touchIdAuth = true;

  system.defaults = {
    NSGlobalDomain = {
      AppleInterfaceStyle = "Dark";
      AppleScrollerPagingBehavior = true;
      AppleShowScrollBars = "Automatic";
      NSAutomaticCapitalizationEnabled = false;
      NSAutomaticPeriodSubstitutionEnabled = true;
      NSAutomaticSpellingCorrectionEnabled = false;
    };

    menuExtraClock = {
      FlashDateSeparators = false;
      Show24Hour = true;
      ShowAMPM = true;
      ShowDate = 0;
      ShowDayOfWeek = true;
      ShowSeconds = true;
    };

    WindowManager = {
      AutoHide = false;
      EnableTilingByEdgeDrag = false;
      EnableTilingOptionAccelerator = false;
      EnableTopTilingByEdgeDrag = false;
      GloballyEnabled = false;
      HideDesktop = true;
      StageManagerHideWidgets = false;
      StandardHideDesktopIcons = true;
      StandardHideWidgets = false;
    };

    screencapture.target = "file";

    # Native menu bar extras are hidden; SketchyBar's control panel covers them.
    controlcenter = {
      AirDrop = false;
      BatteryShowPercentage = false;
      Bluetooth = false;
      Display = false;
      FocusModes = false;
      NowPlaying = false;
      Sound = false;
    };

    screensaver = {
      askForPassword = true;
      askForPasswordDelay = 0;
    };

    dock = {
      autohide = true;
      expose-group-apps = true;
      magnification = true;
      minimize-to-application = true;
      orientation = "bottom";
      show-recents = false;
      tilesize = 23;
      persistent-apps = [
        { app = "/System/Cryptexes/App/System/Applications/Safari.app"; }
        { app = "/System/Applications/Calendar.app"; }
        { app = "/System/Applications/Mail.app"; }
        { app = "/System/Applications/Photos.app"; }
        { app = "/System/Applications/Messages.app"; }
        { app = "/System/Applications/Reminders.app"; }
        { app = "/Applications/vesktop.app"; }
        { app = "/Applications/Spotify.app"; }
        { app = "/System/Applications/Weather.app"; }
        { app = "/Applications/Notability.app"; }
        { app = "/System/Applications/System Settings.app"; }
        { app = "/Applications/Highball.app"; }
        { app = "/Applications/Rex.app"; }
        { app = "/Applications/Zed.app"; }
        { app = "/Applications/Console.app"; }
        { app = "/Applications/nxLaunch.app"; }
        { app = "/Applications/OneClient.app"; }
        { app = "/Applications/Blockintosh.app"; }
        { app = "/Applications/Cinnabar.app"; }
        { app = "/Applications/Horizon.app"; }
        { app = "/System/Applications/iPhone Mirroring.app"; }
      ];
      persistent-others = [
        { folder = "/Users/greyson/Downloads"; }
      ];
    };

    finder = {
      AppleShowAllFiles = true;
      CreateDesktop = false;
      FXPreferredViewStyle = "icnv";
      ShowPathbar = true;
      ShowStatusBar = false;
    };

    trackpad = {
      Clicking = false;
      Dragging = false;
      TrackpadCornerSecondaryClick = 0;
      TrackpadFourFingerHorizSwipeGesture = 2;
      TrackpadFourFingerPinchGesture = 2;
      TrackpadFourFingerVertSwipeGesture = 2;
      TrackpadMomentumScroll = true;
      TrackpadPinch = true;
      TrackpadRightClick = true;
      TrackpadRotate = true;
      TrackpadThreeFingerDrag = false;
      TrackpadThreeFingerHorizSwipeGesture = 2;
      TrackpadThreeFingerVertSwipeGesture = 2;
      TrackpadTwoFingerDoubleTapGesture = true;
      TrackpadTwoFingerFromRightEdgeSwipeGesture = 3;
    };

    CustomUserPreferences = {
      "NSGlobalDomain" = {
        AppleLanguages = [ "en-US" ];
        AppleLocale = "en_US";
        AppleICUForce24HourTime = true;
        AppleMenuBarVisibleInFullscreen = false;
        AppleMiniaturizeOnDoubleClick = false;
        # Single bar: SketchyBar owns the top edge. The native menu bar
        # auto-hides and still appears when the pointer touches the top,
        # so menu bar apps stay reachable.
        "_HIHideMenuBar" = true;
      };
      "com.apple.controlcenter" = {
        "NSStatusItem VisibleCC Battery" = false;
        "NSStatusItem VisibleCC Clock" = false;
        "NSStatusItem VisibleCC UserSwitcher" = false;
        "NSStatusItem VisibleCC WiFi" = false;
        Battery = 24;
        Clock = 24;
        UserSwitcher = 24;
        WiFi = 24;
        Siri = 24;
        Spotlight = 24;
        ScreenMirroring = 24;
        MusicRecognition = 24;
      };
      "com.apple.screencapture" = {
        style = "display";
        "target-screenrecording" = "file";
        "target-screenshot" = "file";
        video = 1;
      };
      "com.apple.AppleMultitouchTrackpad" = {
        TrackpadFiveFingerPinchGesture = 2;
        TrackpadHandResting = true;
        TrackpadHorizScroll = true;
        TrackpadScroll = true;
        TrackpadThreeFingerTapGesture = 0;
        USBMouseStopsTrackpad = false;
      };
    };
  };

  # Sleep / display timers (battery and AC), as captured from pmset.
  system.activationScripts.pmset.text = ''
    /usr/bin/pmset -a hibernatemode 3 standby 1 powernap 1 ttyskeepawake 1 tcpkeepalive 1 disksleep 10
    /usr/bin/pmset -b displaysleep 5 sleep 1 womp 0
    /usr/bin/pmset -c displaysleep 10 sleep 0 womp 1
  '';

  # The application firewall was enabled on the original machine.
  system.activationScripts.firewall.text = ''
    /usr/libexec/ApplicationFirewall/socketfilterfw --setglobalstate on
  '';

  # The configured screen saver was a third-party .saver that no longer exists,
  # which left the lock screen blank. Point it at a built-in one.
  system.activationScripts.screensaver.text = ''
    sudo -u ${user} defaults -currentHost write com.apple.screensaver moduleDict \
      -dict moduleName "Random" path "/System/Library/Screen Savers/Random.saver" type -int 0 || true
  '';

  # Custom lock-screen wallpaper (pixel-art Tokyo Night space scene).
  system.activationScripts.lockscreen.text = ''
    if [ -f ${../..}/home/rice/lockscreen/space-lock.png ]; then
      mkdir -p /Library/Caches
      cp ${../..}/home/rice/lockscreen/space-lock.png /Library/Caches/com.apple.desktop.admin.png || true
    fi
  '';
}
