{
  config,
  pkgs,
  lib,
  inputs,
  system,
  ...
}:
let
  unstable = import inputs.nixpkgs-unstable {
    inherit system;
    config.allowUnfree = true;
  };
in
{
  stylix.targets.gnome.enable = false;
  stylix.targets.firefox.profileNames = [ "default" ];

  # Boat's panel is 1920x1080 (the shared profile defaults to spider's).
  wayland.windowManager.hyprland.settings.monitor = lib.mkForce [
    "eDP-1, 1920x1080@60, 0x0, 1"
    ",preferred,auto-right,1"
  ];

  programs.alacritty = {
    enable = true;
    settings = {
      keyboard = {
        bindings = [
          {
            key = "Return";
            mods = "Control|Shift";
            action = "SpawnNewInstance";
          }
        ];
      };
    };
  };

  home = {
    username = "alexander";
    homeDirectory = "/home/alexander";
    packages = with pkgs; [
      unstable.age
      unstable.localsend
      unstable.vlc
      unstable.spotify
      unstable.bitwarden-desktop
      unstable.claude-code
      nodejs
      unstable.bun
      pnpm
      jq
      gh
      ripgrep
      lazygit
      imagemagick
      libnotify
      btop
      bubblewrap
      drawio
      telegram-desktop
      discord
      ungoogled-chromium
      sage
    ];

    sessionVariables.PNPM_HOME = "${config.xdg.dataHome}/pnpm";
    sessionPath = [
      "${config.xdg.dataHome}/pnpm"
      "${config.home.homeDirectory}/.cargo/bin"
    ];
  };

  # Keep at the release this home was first created with.
  home.stateVersion = "22.05";

  programs.home-manager.enable = true;

  programs.mullvad-vpn.enable = true;

  gtk = {
    enable = true;
    gtk3.extraConfig = {
      gtk-application-prefer-dark-theme = true;
    };
    gtk4.extraConfig = {
      gtk-application-prefer-dark-theme = true;
    };
  };

  dconf.settings."org/gnome/desktop/interface" = {
    color-scheme = "prefer-dark";
  };

  xdg = {
    enable = true;
    mimeApps = {
      enable = true;
      defaultApplications = {
        "inode/directory" = [ "thunar.desktop" ];
        "application/pdf" = [ "org.pwmt.zathura.desktop" ];
        "image/png" = [ "imv.desktop" ];
        "image/jpeg" = [ "imv.desktop" ];
        "image/gif" = [ "imv.desktop" ];
        "image/webp" = [ "imv.desktop" ];
        "image/svg+xml" = [ "imv.desktop" ];
        "video/mp4" = [ "vlc.desktop" ];
        "video/x-matroska" = [ "vlc.desktop" ];
        "video/webm" = [ "vlc.desktop" ];
        "text/html" = [ "firefox.desktop" ];
        "application/xhtml+xml" = [ "firefox.desktop" ];
        "x-scheme-handler/http" = [ "firefox.desktop" ];
        "x-scheme-handler/https" = [ "firefox.desktop" ];
        "x-scheme-handler/about" = [ "firefox.desktop" ];
        "x-scheme-handler/unknown" = [ "firefox.desktop" ];
      };
    };
  };

  programs.firefox = {
    enable = true;
    package = unstable.firefox;
    configPath = ".mozilla/firefox";

    profiles.default = {
      id = 0;
      settings = {
        "layout.css.prefers-color-scheme.content-override" = 0;
        "ui.systemUsesDarkTheme" = 1;
        "browser.theme.dark-private-windows" = true;
      };
    };
  };

  programs.git = {
    # stateVersion 22.05 would otherwise default this to "openpgp",
    # clashing with the ssh format set in profiles/git.nix.
    signing.format = null;
    iniContent.commit.gpgsign = false;
  };

  programs.imv.enable = true;
  programs.zathura.enable = true;

  programs.yazi = {
    enable = true;
    enableZshIntegration = true;
    shellWrapperName = "yy";
  };

  programs.zsh = {
    enable = true;
    dotDir = config.home.homeDirectory;
    initContent = ''
      export PATH=$PATH:~/mutable_node_modules/bin/

      alias dnvim='nix run ~/source/nollevim'
    '';
  };

  programs.kitty.enable = true; # required for the default Hyprland config

  # Notifications + control center (bell in waybar, or $mod+N).
  services.swaync = {
    enable = true;
    settings = {
      positionX = "right";
      positionY = "top";
      layer = "overlay";
      control-center-layer = "top";
      control-center-margin-top = 8;
      control-center-margin-right = 8;
      control-center-margin-bottom = 8;
      control-center-width = 420;
      notification-window-width = 400;
      timeout = 6;
      timeout-low = 3;
      timeout-critical = 0;
      fit-to-screen = true;
      hide-on-clear = true;
      widgets = [
        "title"
        "dnd"
        "buttons-grid"
        "mpris"
        "notifications"
      ];
      widget-config = {
        title = {
          text = "Notifications";
          clear-all-button = true;
          button-text = "Clear";
        };
        dnd.text = "Do not disturb";
        mpris.image-size = 64;
        buttons-grid.actions = [
          {
            label = "󰤨";
            command = "alacritty --class wifitui_popup -e wifitui";
          }
          {
            label = "󰂯";
            command = "alacritty --class bluetui_popup -e bluetui";
          }
          {
            label = "󰝟";
            command = "${pkgs.swayosd}/bin/swayosd-client --output-volume mute-toggle";
          }
          {
            label = "󰍭";
            command = "${pkgs.swayosd}/bin/swayosd-client --input-volume mute-toggle";
          }
          {
            label = "󰌾";
            command = "loginctl lock-session";
          }
          {
            label = "󰐥";
            command = "power-menu";
          }
        ];
      };
    };
    # Rounded corners on top of Stylix's colors.
    style = lib.mkAfter ''
      .notification-row .notification-background .notification,
      .control-center .notification-row .notification-background {
        border-radius: 12px;
      }
      .control-center {
        border-radius: 14px;
        border: 2px solid @base02;
      }
      .widget-buttons-grid > flowbox > flowboxchild > button {
        border-radius: 10px;
        font-size: 16pt;
        min-width: 48px;
        min-height: 40px;
      }
    '';
  };

  home.sessionVariables = {
    BROWSER = "firefox";
    EDITOR = "nvim";
    MOZ_ENABLE_WAYLAND = "1";
    NIXOS_OZONE_WL = "1";
  };
}
