{ config, lib, pkgs, ... }:

with lib;

{
  options.dotfiles.users = {
    enable = mkEnableOption "user configuration";

    primaryUser = {
      name = mkOption {
        type = types.str;
        default = config.dotfiles.user;
        description = "Primary user name";
      };

      description = mkOption {
        type = types.str;
        default = config.dotfiles.user;
        description = "User description";
      };

      extraGroups = mkOption {
        type = types.listOf types.str;
        default = [ "wheel" "networkmanager" ];
        description = "Extra groups for the primary user";
      };

      shell = mkOption {
        type = types.package;
        default = pkgs.bash;
        description = "Default shell for the primary user";
      };
    };
  };

  config = mkIf config.dotfiles.users.enable {
    users.users.${config.dotfiles.users.primaryUser.name} = {
      isNormalUser = true;
      description = config.dotfiles.users.primaryUser.description;
      extraGroups = config.dotfiles.users.primaryUser.extraGroups ++
        (optionals config.dotfiles.features.development [ "docker" "libvirtd" ]);
      shell = config.dotfiles.users.primaryUser.shell;
    };

    # Enable sudo for wheel group
    security.sudo.wheelNeedsPassword = false;
  };
}