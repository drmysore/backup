{ config, lib, pkgs, ... }:

with lib;

{
  options.dotfiles.security = {
    enable = mkEnableOption "security hardening";

    sudo = {
      wheelNeedsPassword = mkOption {
        type = types.bool;
        default = false;
        description = "Whether wheel group users need password for sudo";
      };
    };

    polkit = mkEnableOption "PolicyKit";
  };

  config = mkIf config.dotfiles.security.enable {
    # Sudo configuration
    security.sudo = {
      enable = true;
      wheelNeedsPassword = config.dotfiles.security.sudo.wheelNeedsPassword;
    };

    # PolicyKit
    security.polkit.enable = mkIf config.dotfiles.security.polkit true;

    # RTKit (realtime scheduling)
    security.rtkit.enable = true;

    # PAM configuration
    security.pam.services = {
      login.enableGnomeKeyring = true;
    };
  };
}