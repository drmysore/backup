{ config, lib, pkgs, inputs, ... }:

with lib;

{
  options.dotfiles.wayland = {
    enable = mkEnableOption "Wayland support";

    compositor = mkOption {
      type = types.enum [ "hyprland" "sway" ];
      default = "hyprland";
      description = "Wayland compositor to use";
    };
  };

  config = mkIf config.dotfiles.wayland.enable {
    # Enable Wayland
    services.xserver.enable = true;

    # Hyprland
    programs.hyprland = mkIf (config.dotfiles.wayland.compositor == "hyprland") {
      enable = true;
      package = inputs.hyprland.packages.${pkgs.system}.hyprland;
    };

    # Sway
    programs.sway = mkIf (config.dotfiles.wayland.compositor == "sway") {
      enable = true;
      wrapperFeatures.gtk = true;
    };

    # Wayland-specific packages
    environment.systemPackages = with pkgs; [
      # Wayland utilities
      wayland
      wayland-utils
      wl-clipboard
      wlr-randr

      # Screenshot tools
      grim
      slurp

      # Notification daemon
      mako

      # Application launcher
      wofi
      rofi-wayland

      # Status bar
      waybar

      # Terminal
      foot
      alacritty

      # File manager
      thunar

      # Image viewer
      imv

      # Video player
      mpv
    ];

    # XDG portal
    xdg.portal = {
      enable = true;
      wlr.enable = mkIf (config.dotfiles.wayland.compositor == "sway") true;
      extraPortals = with pkgs; [
        xdg-desktop-portal-gtk
      ];
    };

    # Environment variables
    environment.sessionVariables = {
      NIXOS_OZONE_WL = "1";
      MOZ_ENABLE_WAYLAND = "1";
      QT_QPA_PLATFORM = "wayland";
      GDK_BACKEND = "wayland";
      SDL_VIDEODRIVER = "wayland";
      CLUTTER_BACKEND = "wayland";
    };
  };
}