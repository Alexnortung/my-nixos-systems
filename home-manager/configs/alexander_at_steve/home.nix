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
    config = {
      allowUnfree = true;
    }
    // (import ../../../config/permitted-insecure-packages.nix {
      inherit lib;
      permittedInsecurePackages = [ "beekeeper-studio" ];
    });
  };

  # Minecraft 26.x renders through SDL3 with OpenGL/Vulkan backends, which dlopen
  # libraries the stock wrapper's LD_LIBRARY_PATH doesn't include
  # ("graphics backend was not found").
  modrinth-app = unstable.modrinth-app.overrideAttrs (old: {
    runtimeDependencies =
      old.runtimeDependencies
      + ":"
      + lib.makeLibraryPath (
        with unstable;
        [
          libglvnd
          vulkan-loader
          wayland
          libxkbcommon
          libdecor
          libxi
          libxfixes
          libxscrnsaver
          libxtst
          libxcb
        ]
      );
  });
in
{
  # Home Manager needs a bit of information about you and the
  # paths it should manage.
  home = {
    username = "alexander";
    homeDirectory = "/home/alexander";
    packages = with pkgs; [
      unstable.kdePackages.kdenlive
      unstable.godot
      modrinth-app
      unstable.deploy-rs
      unstable.lutris
      unstable.wineWow64Packages.stableFull
      bottles
      unstable.winetricks
      # nodejs
      bun
      unstable.yarn-berry
      lmms
      bitwig-studio
      krita
      unstable.beekeeper-studio
      gftp
      unstable.prusa-slicer
      blender
      ffmpeg
      unstable.bruno
      unstable.webcord
      freecad
      kicad
      # legendary-gl
      heroic
      # unstable.openscad-unstable
      unstable.obsidian
      unstable.chromium
      unstable.claude-code

      unstable.gh
      inputs.gjc.packages.${system}.default
      (pkgs.callPackage ../../packages/learnharness.nix { })
    ];

    sessionVariables = {
      EDITOR = "nvim";
    };
  };

  coding-agents.pi-coding-agent = {
    # enable = true;
  };

  nixpkgs.config.allowUnfree = true;
  nixpkgs.config.allowUnfreePredicate = pkg: true;
  nixpkgs.overlays = [ inputs.coding-agents.overlays.default ];

  # This value determines the Home Manager release that your
  # configuration is compatible with. This helps avoid breakage
  # when a new Home Manager release introduces backwards
  # incompatible changes.
  #
  # You can update Home Manager without changing this value. See
  # the Home Manager release notes for a list of state version
  # changes in each release.
  home.stateVersion = "22.05";

  # Let Home Manager install and manage itself.
  programs.home-manager.enable = true;

  programs.alacritty = {
    enable = true;
    settings = builtins.fromTOML (builtins.readFile ../../../config/alacritty.toml);
  };

  programs.git = {
    settings = {
      user.email = "alex_nortung@live.dk";
    };
    iniContent = {
      gpg.format = "ssh";
      user.signingkey = "/home/alexander/.ssh/id_rsa.pub";
    };
  };

  programs.zsh = {
    enable = true;
    dotDir = config.home.homeDirectory;
    shellAliases = {
      claude-work = "CLAUDE_CONFIG_DIR=$HOME/.claude-work claude";
    };
    initContent = ''
      export PATH=$PATH:~/.node_modules/bin/
      export PATH="/home/alexander/.bun/bin:$PATH"
      export XDG_DATA_DIRS=$XDG_DATA_DIRS:/usr/share:/var/lib/flatpak/exports/share:$HOME/.local/share/flatpak/exports/share
    '';
  };
}
