{ lib, ... }:

with lib;

{
  # Global configuration options for all systems
  options.dotfiles = {
    user = mkOption {
      type = types.str;
      default = "supreeth";
      description = "Primary user name";
    };

    features = {
      desktop = mkOption {
        type = types.bool;
        default = true;
        description = "Enable desktop environment";
      };

      development = mkOption {
        type = types.bool;
        default = false;
        description = "Enable development tools";
      };

      gaming = mkOption {
        type = types.bool;
        default = false;
        description = "Enable gaming packages";
      };

      wayland = mkOption {
        type = types.bool;
        default = false;
        description = "Enable Wayland/Hyprland";
      };

      wifi-optimization = mkOption {
        type = types.bool;
        default = true;
        description = "Enable WiFi optimization patches";
      };
    };

    system = {
      hostname = mkOption {
        type = types.str;
        default = "nixos";
        description = "System hostname";
      };

      timezone = mkOption {
        type = types.str;
        default = "America/New_York";
        description = "System timezone";
      };

      locale = mkOption {
        type = types.str;
        default = "en_US.UTF-8";
        description = "System locale";
      };
    };

    hardware = {
      nvidia = mkOption {
        type = types.bool;
        default = false;
        description = "Enable NVIDIA drivers";
      };

      amd = mkOption {
        type = types.bool;
        default = false;
        description = "Enable AMD drivers";
      };

      bluetooth = mkOption {
        type = types.bool;
        default = true;
        description = "Enable Bluetooth";
      };

      printing = mkOption {
        type = types.bool;
        default = true;
        description = "Enable printing";
      };
    };
  };
}