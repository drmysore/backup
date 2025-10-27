{ config, pkgs, ... }:

{
  imports = [
    ./hardware-configuration.nix
  ];

  # Host-specific configuration
  dotfiles = {
    system = {
      hostname = "nixos";
      timezone = "America/New_York";
    };

    # Customize features for this host
    features = {
      wifi-optimization = true;
    };

    # Hardware-specific settings
    hardware = {
      nvidia = false;  # Set to true if you have NVIDIA
      amd = false;     # Set to true if you have AMD
      bluetooth = true;
      printing = true;
    };
  };

  # Host-specific packages
  environment.systemPackages = with pkgs; [
    # Add any host-specific packages here
  ];

  # Host-specific services
  # services.something.enable = true;
}