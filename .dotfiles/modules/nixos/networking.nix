{ config, lib, pkgs, ... }:

with lib;

{
  options.dotfiles.networking = {
    enable = mkEnableOption "networking configuration";

    hostName = mkOption {
      type = types.str;
      default = config.dotfiles.system.hostname;
      description = "System hostname";
    };

    networkManager = {
      enable = mkOption {
        type = types.bool;
        default = true;
        description = "Enable NetworkManager";
      };

      wifi = {
        optimizations = mkOption {
          type = types.bool;
          default = config.dotfiles.features.wifi-optimization;
          description = "Enable WiFi optimizations";
        };
      };
    };

    firewall = {
      enable = mkOption {
        type = types.bool;
        default = true;
        description = "Enable firewall";
      };

      allowedTCPPorts = mkOption {
        type = types.listOf types.port;
        default = [];
        description = "TCP ports to allow through firewall";
      };

      allowedUDPPorts = mkOption {
        type = types.listOf types.port;
        default = [];
        description = "UDP ports to allow through firewall";
      };
    };

    tailscale = {
      enable = mkOption {
        type = types.bool;
        default = false;
        description = "Enable Tailscale VPN";
      };
    };
  };

  config = mkIf config.dotfiles.networking.enable {
    networking = {
      hostName = config.dotfiles.networking.hostName;

      networkmanager = mkIf config.dotfiles.networking.networkManager.enable {
        enable = true;

        settings = mkIf config.dotfiles.networking.networkManager.wifi.optimizations {
          main = {
            dhcp = "internal";
            "ipv6.ip6-privacy" = "2";
          };
          wifi = {
            "wifi.backend" = "wpa_supplicant";
            "wifi.scan-rand-mac-address" = "yes";
            "wifi.pmf" = "1";
            "wifi.ft-eap" = "yes";
          };
          connection = {
            "wifi.powersave" = "2";
            "ipv6.method" = "auto";
          };
        };
      };

      firewall = mkIf config.dotfiles.networking.firewall.enable {
        enable = true;
        allowedTCPPorts = config.dotfiles.networking.firewall.allowedTCPPorts;
        allowedUDPPorts = config.dotfiles.networking.firewall.allowedUDPPorts;
      };
    };

    # Tailscale
    services.tailscale.enable = mkIf config.dotfiles.networking.tailscale.enable true;

    # WiFi tools
    environment.systemPackages = mkIf config.dotfiles.networking.networkManager.wifi.optimizations (with pkgs; [
      iw
      wirelesstools  # Note: package name in nixpkgs
      wavemon
      iperf3
      ethtool
    ]);
  };
}