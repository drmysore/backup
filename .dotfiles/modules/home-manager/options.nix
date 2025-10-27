{ lib, ... }:

with lib;

{
  options.dotfiles.user = {
    name = mkOption {
      type = types.str;
      default = "user";
      description = "Username";
    };

    email = mkOption {
      type = types.str;
      default = "user@example.com";
      description = "User email address";
    };

    features = {
      development = mkOption {
        type = types.bool;
        default = false;
        description = "Enable development tools";
      };

      desktop = mkOption {
        type = types.bool;
        default = false;
        description = "Enable desktop applications";
      };

      shell-enhancements = mkOption {
        type = types.bool;
        default = true;
        description = "Enable shell enhancements and modern CLI tools";
      };
    };

    programs = {
      git = mkOption {
        type = types.bool;
        default = true;
        description = "Enable Git configuration";
      };

      neovim = mkOption {
        type = types.bool;
        default = false;
        description = "Enable Neovim configuration";
      };

      vscode = mkOption {
        type = types.bool;
        default = false;
        description = "Enable VSCode configuration";
      };

      firefox = mkOption {
        type = types.bool;
        default = false;
        description = "Enable Firefox configuration";
      };

      terminal = mkOption {
        type = types.str;
        default = "xterm";
        description = "Preferred terminal emulator";
      };
    };
  };
}