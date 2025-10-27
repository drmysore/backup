{ pkgs, lib, inputs, ... }:

with lib;

{
  imports = [
    ../../../lib/options.nix
    ../boot.nix
    ../hardware.nix
    ../networking.nix
    ../users.nix
    ../security.nix
    ../desktop
    ../development.nix
    ../virtualization.nix
    ../wayland
  ];

  dotfiles = {
    boot.enable = true;
    hardware.enable = true;
    networking.enable = true;
    users.enable = true;
    security.enable = true;
    desktop.enable = true;

    features = {
      desktop = true;
      development = true;
      wayland = true;
      wifi-optimization = true;
      gaming = true;
    };

    development = {
      enable = true;
      languages = {
        python = true;
        rust = true;
        go = true;
        node = true;
        java = true;
      };
      editors = {
        vscode = true;
        neovim = true;
      };
      tools = {
        git = true;
        docker = true;
        bazel = true;
      };
    };

    networking = {
      tailscale.enable = true;
      firewall = {
        allowedTCPPorts = [ 3000 8000 8080 8443 ];
      };
    };

    hardware = {
      nvidia = false;  # Set to true if you have NVIDIA
      amd = false;     # Set to true if you have AMD
      bluetooth = true;
      printing = true;
    };
  };

  # System basics
  time.timeZone = "America/New_York";
  i18n.defaultLocale = "en_US.UTF-8";

  # Enable flakes
  nix.settings.experimental-features = [ "nix-command" "flakes" ];

  # Allow unfree packages
  nixpkgs.config.allowUnfree = true;

  system.stateVersion = "25.05";

  # Wayland/Hyprland
  programs.hyprland = {
    enable = true;
    package = inputs.hyprland.packages.${pkgs.system}.hyprland;
  };

  # Gaming
  programs.steam = {
    enable = true;
    remotePlay.openFirewall = true;
    dedicatedServer.openFirewall = true;
  };

  # Complete system packages
  environment.systemPackages = with pkgs; [
    # Basic tools
    vim git wget curl htop tree unzip zip

    # Desktop apps (from desktop preset)
    firefox kdePackages.kate file-roller vlc
    discord spotify gimp libreoffice thunderbird

    # Development tools (from development preset)
    docker-compose kubernetes kubectl postman dbeaver-bin
    # Media
    obs-studio
    kdePackages.kdenlive  # Use the new Qt6 version
    audacity
    blender

    # System tools
    wireshark
    nmap
    tcpdump
    iotop
    lsof

    # Gaming
    lutris
    bottles
    wine
    winetricks

    # Wayland tools
    waybar
    wofi
    grim
    slurp
    wl-clipboard
    swaynotificationcenter
  ];

  # Hardware acceleration
  hardware.graphics = {
    enable = true;
    enable32Bit = true;
  };

  # Enable additional virtualization
  virtualisation = {
    libvirtd.enable = true;
    spiceUSBRedirection.enable = true;
  };

  # Performance optimizations
  zramSwap.enable = true;
  services.fstrim.enable = true;
}