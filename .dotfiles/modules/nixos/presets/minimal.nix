{ pkgs, lib, ... }:

with lib;

{
  imports = [
    ../../../lib/options.nix
    ../boot.nix
    ../hardware.nix
    ../networking.nix
    ../users.nix
    ../security.nix
  ];

  dotfiles = {
    boot.enable = true;
    hardware.enable = true;
    networking.enable = true;
    users.enable = true;
    security.enable = true;

    features = {
      desktop = mkDefault false;
      development = mkDefault false;
      wayland = mkDefault false;
      wifi-optimization = mkDefault true;
    };
  };

  # System basics
  time.timeZone = "America/New_York";
  i18n.defaultLocale = "en_US.UTF-8";

  # Enable flakes
  nix.settings.experimental-features = [ "nix-command" "flakes" ];

  # Allow unfree packages
  nixpkgs.config.allowUnfree = true;

  # Basic system packages
  environment.systemPackages = with pkgs; [
    vim
    git
    wget
    curl
    htop
    tree
    unzip
    zip
  ];

  system.stateVersion = "25.05";
}