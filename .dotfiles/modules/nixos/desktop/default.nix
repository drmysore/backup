{ config, lib, pkgs, ... }:

with lib;

{
  options.dotfiles.desktop = {
    enable = mkEnableOption "desktop environment";

    environment = mkOption {
      type = types.enum [ "kde" "gnome" "xfce" ];
      default = "kde";
      description = "Desktop environment to use";
    };

    displayManager = mkOption {
      type = types.enum [ "sddm" "gdm" "lightdm" ];
      default = "sddm";
      description = "Display manager to use";
    };

    xserver = {
      enable = mkOption {
        type = types.bool;
        default = true;
        description = "Enable X11 windowing system";
      };

      layout = mkOption {
        type = types.str;
        default = "us";
        description = "Keyboard layout";
      };
    };
  };

  config = mkIf config.dotfiles.desktop.enable {
    # X11 and desktop configuration
    services.xserver = mkIf config.dotfiles.desktop.xserver.enable {
      enable = true;
      xkb = {
        layout = config.dotfiles.desktop.xserver.layout;
        variant = "";
      };

      # Display managers (legacy location)
      displayManager = {
        gdm.enable = mkIf (config.dotfiles.desktop.displayManager == "gdm") true;
        lightdm.enable = mkIf (config.dotfiles.desktop.displayManager == "lightdm") true;
      };

      # Desktop environments
      desktopManager = {
        gnome.enable = mkIf (config.dotfiles.desktop.environment == "gnome") true;
        xfce.enable = mkIf (config.dotfiles.desktop.environment == "xfce") true;
      };
    };

    # Display manager (new location)
    services.displayManager = {
      sddm.enable = mkIf (config.dotfiles.desktop.displayManager == "sddm") true;
    };

    # Desktop environment (new location)
    services.desktopManager = {
      plasma6.enable = mkIf (config.dotfiles.desktop.environment == "kde") true;
    };

    # Basic desktop packages
    environment.systemPackages = with pkgs; [
      firefox
      kdePackages.kate  # Use the new Qt6 version
      file-roller
      vlc
    ] ++ (optionals (config.dotfiles.desktop.environment == "kde") [
      kdePackages.dolphin
      kdePackages.konsole
    ]);

    # Font configuration
    fonts = {
      packages = with pkgs; [
        noto-fonts
        noto-fonts-cjk-sans
        noto-fonts-emoji
        liberation_ttf
        fira-code
        fira-code-symbols
        dina-font
        proggyfonts
      ];

      fontconfig = {
        enable = true;
        defaultFonts = {
          serif = [ "Noto Serif" ];
          sansSerif = [ "Noto Sans" ];
          monospace = [ "Fira Code" ];
        };
      };
    };
  };
}