{
  # Core system modules
  boot = import ./boot.nix;
  hardware = import ./hardware.nix;
  networking = import ./networking.nix;
  users = import ./users.nix;
  security = import ./security.nix;

  # Desktop modules
  desktop = import ./desktop;
  wayland = import ./wayland;

  # Development modules
  development = import ./development.nix;
  virtualization = import ./virtualization.nix;

  # Services
  services = import ./services;

  # Presets (combinations of modules)
  presets = import ./presets;
}