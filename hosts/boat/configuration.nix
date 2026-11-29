{
  pkgs,
  config,
  lib,
  inputs,
  ...
}:
let
  system = pkgs.stdenv.hostPlatform.system;
in
{
  imports = [
    ./hardware-configuration.nix
    ../../config/stylix.nix
    ../../modules/programming-pkgs.nix
    ../../modules/comfort-packages.nix
    ../../modules/console.nix
    ../../modules/zsh.nix
    ../../modules/location-denmark.nix
    ../../modules/personal-vpn.nix
    ../../modules/battery-notifier.nix
    ../../modules/ssh-config.nix
    ../../profiles/allow-multicast.nix
    ../../profiles/registries.nix
  ];

  time.timeZone = "Europe/Copenhagen";

  # Keep GRUB: it is what is installed on the EFI partition already.
  boot = {
    loader = {
      efi = {
        # The Dell firmware has dropped its NVRAM boot entry before, so install
        # GRUB to the fallback path \EFI\BOOT\BOOTX64.EFI, which the firmware
        # finds without any boot entry.
        canTouchEfiVariables = false;
        efiSysMountPoint = "/boot";
      };
      grub = {
        enable = true;
        configurationLimit = 25;
        devices = [ "nodev" ];
        efiSupport = true;
        efiInstallAsRemovable = true;
      };
    };
    # Themed by stylix.
    plymouth = {
      enable = true;
      extraConfig = ''
        ShowDelay=0
      '';
    };

    binfmt.emulatedSystems = [ "aarch64-linux" ]; # aarch64 emulation
  };

  services.xserver.xkb = {
    layout = "dk";
    variant = "";
  };

  i18n.defaultLocale = "en_DK.UTF-8";

  i18n.extraLocaleSettings = {
    LC_ADDRESS = "da_DK.UTF-8";
    LC_IDENTIFICATION = "da_DK.UTF-8";
    LC_MEASUREMENT = "da_DK.UTF-8";
    LC_MONETARY = "da_DK.UTF-8";
    LC_NAME = "da_DK.UTF-8";
    LC_NUMERIC = "da_DK.UTF-8";
    LC_PAPER = "da_DK.UTF-8";
    LC_TELEPHONE = "da_DK.UTF-8";
    LC_TIME = "da_DK.UTF-8";
  };

  networking = {
    hostName = "boat";
    networkmanager.enable = true;
    useDHCP = false;
    enableIPv6 = true;
    interfaces.enp0s31f6.useDHCP = true;
    interfaces.wlp3s0.useDHCP = true;
    firewall.checkReversePath = lib.mkForce "loose";

    # Peer 10.101.0.3 on end (see hosts/end/wireguard.nix).
    wg-quick.interfaces.end-portal = {
      address = [ "10.101.0.3/32" ];
      privateKeyFile = "/etc/nixos/secret/wg-keys/boat-private";
    };
  };

  services.pipewire = {
    enable = true;
    alsa.enable = true;
    alsa.support32Bit = true;
    pulse.enable = true;
  };

  services.mullvad-vpn.enable = true;

  services.fwupd.enable = true;

  services.printing.enable = true;
  services.avahi = {
    enable = true;
    openFirewall = true;
    nssmdns4 = true;
  };

  services.batteryNotifier = {
    enable = true;
    notifyCapacity = 15;
    hibernateCapacity = 5;
  };

  services.greetd.enable = true;
  programs.regreet.enable = true;

  security.pam.services = {
    greetd.enableGnomeKeyring = true;
    greetd-password.enableGnomeKeyring = true;
    login.enableGnomeKeyring = true;
  };

  services.dbus.packages = [
    pkgs.gnome-keyring
    pkgs.gcr
  ];

  programs.nix-ld.enable = true;

  programs.neovim = {
    enable = true;
    defaultEditor = true;
  };

  services.libinput = {
    enable = true;
    touchpad.tapping = true;
    touchpad.naturalScrolling = true;
  };

  nix = {
    package = pkgs.nix;
    settings = {
      experimental-features = [
        "nix-command"
        "flakes"
      ];
      trusted-users = [
        "root"
        "alexander"
      ];
    };
  };

  hardware.bluetooth.enable = true;
  services.blueman.enable = true;

  programs.nm-applet.enable = true;

  # Trash, removable drives, phones (MTP) and network shares for GTK apps
  # such as Thunar.
  services.gvfs.enable = true;

  fonts.packages = with pkgs; [
    fira-code
    font-awesome
    nerd-fonts.symbols-only
    hasklig
  ];

  programs.hyprland = {
    enable = true;
    withUWSM = true;
  };

  hardware.graphics = {
    enable = true;
    enable32Bit = true;
  };

  programs.gnupg.agent.enable = true;

  programs.firefox.enable = true;

  programs.steam.enable = true;

  virtualisation.docker.enable = true;

  users = {
    users = {
      alexander = {
        shell = pkgs.zsh;
        isNormalUser = true;
        extraGroups = [
          "wheel"
          "vboxusers"
          "docker"
          "kvm"
          "audio"
          "networkmanager"
        ];
      };
    };
    extraGroups.vboxusers.members = [ "alexander" ];
    extraGroups.docker.members = [ "alexander" ];
  };

  security.polkit.enable = true;

  services.gnome.gcr-ssh-agent.enable = true;
  services.gnome.gnome-keyring.enable = true;

  environment.systemPackages = with pkgs; [
    inputs.agenix.packages.${system}.agenix
    inputs.deploy-rs.packages.${system}.default
    wireguard-tools
    seahorse
    docker-compose
    bashmount
    gparted
    xev
    wl-clipboard
    brightnessctl # Brightness from terminal
    libreoffice
    zip
    unzip
    trash-cli
    ncdu
    tmate
    bvi # hex editor with vim bindings
  ];

  # This value determines the NixOS release from which the default
  # settings for stateful data were taken. Leave it at the release of
  # the first install of this system.
  system.stateVersion = "21.05"; # Did you read the comment?
}
