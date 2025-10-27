{ pkgs, lib, ... }:

with lib;

{
  imports = [
    ./minimal.nix
    ../desktop
  ];

  dotfiles = {
    features = {
      desktop = mkDefault true;
      development = mkDefault false;
      wayland = mkDefault false;
      wifi-optimization = mkDefault true;
    };

    desktop.enable = true;
    hardware = {
      bluetooth = mkDefault true;
      printing = mkDefault true;
    };
  };

  # Additional desktop packages
  environment.systemPackages = with pkgs; [
    discord
    spotify
    gimp
    libreoffice
    thunderbird
  ];
}