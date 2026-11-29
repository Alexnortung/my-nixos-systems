{ inputs, ... }:

let
  system = "x86_64-linux";
  pkgs = import inputs.nixos-stable {
    inherit system;
    config = {
      allowUnfree = true;
    };
  };
in
inputs.home-manager.lib.homeManagerConfiguration {
  inherit pkgs;

  modules = [
    inputs.stylix.homeModules.stylix
    ../../../config/stylix.nix
    ../../profiles/nvim.nix
    ./home.nix
    ../../profiles/direnv.nix
    ../../profiles/git.nix
    ../../profiles/hyprland.nix
    ../../profiles/rofi.nix
    ../../profiles/opencode
  ];

  extraSpecialArgs = {
    inherit system inputs;
  };
}
