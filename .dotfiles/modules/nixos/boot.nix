{ config, lib, pkgs, ... }:

with lib;

{
  options.dotfiles.boot = {
    enable = mkEnableOption "custom boot configuration";

    loader = mkOption {
      type = types.enum [ "systemd-boot" "grub" ];
      default = "systemd-boot";
      description = "Bootloader to use";
    };

    kernelParams = mkOption {
      type = types.listOf types.str;
      default = [];
      description = "Additional kernel parameters";
    };

    enableWifiOptimization = mkOption {
      type = types.bool;
      default = config.dotfiles.features.wifi-optimization;
      description = "Enable WiFi optimization kernel parameters";
    };
  };

  config = mkIf config.dotfiles.boot.enable {
    boot = {
      loader = mkMerge [
        (mkIf (config.dotfiles.boot.loader == "systemd-boot") {
          systemd-boot.enable = true;
          efi.canTouchEfiVariables = true;
        })
        (mkIf (config.dotfiles.boot.loader == "grub") {
          grub = {
            enable = true;
            efiSupport = true;
            device = "nodev";
          };
          efi.canTouchEfiVariables = true;
        })
      ];

      kernelParams = config.dotfiles.boot.kernelParams ++
        (optionals config.dotfiles.boot.enableWifiOptimization [
          "iwlwifi.power_save=1"
          "iwlwifi.uapsd_disable=0"
          "net.core.rmem_max=16777216"
          "net.core.wmem_max=16777216"
        ]);

      kernelModules = optionals config.dotfiles.boot.enableWifiOptimization [ "mt7925e" ];

      kernel.sysctl = mkIf config.dotfiles.boot.enableWifiOptimization {
        "net.core.rmem_default" = 262144;
        "net.core.rmem_max" = 16777216;
        "net.core.wmem_default" = 262144;
        "net.core.wmem_max" = 16777216;
        "net.ipv4.tcp_rmem" = "4096 87380 16777216";
        "net.ipv4.tcp_wmem" = "4096 65536 16777216";
        "net.ipv4.tcp_fastopen" = 3;
        "net.core.netdev_max_backlog" = 5000;
      };
    };

    # Enable firmware for WiFi optimization
    hardware = mkIf config.dotfiles.boot.enableWifiOptimization {
      enableRedistributableFirmware = true;
      firmware = with pkgs; [ linux-firmware wireless-regdb ];
    };
  };
}