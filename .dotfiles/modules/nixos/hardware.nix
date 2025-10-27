{ config, lib, pkgs, ... }:

with lib;

{
  options.dotfiles.hardware = {
    enable = mkEnableOption "hardware configuration";

    graphics = {
      nvidia = mkOption {
        type = types.bool;
        default = config.dotfiles.hardware.nvidia;
        description = "Enable NVIDIA graphics";
      };

      amd = mkOption {
        type = types.bool;
        default = config.dotfiles.hardware.amd;
        description = "Enable AMD graphics";
      };
    };

    audio = {
      enable = mkOption {
        type = types.bool;
        default = true;
        description = "Enable audio";
      };

      pipewire = mkOption {
        type = types.bool;
        default = true;
        description = "Use PipeWire instead of PulseAudio";
      };
    };

    # Note: bluetooth and printing options are defined in lib/options.nix
  };

  config = mkIf config.dotfiles.hardware.enable {
    # Graphics
    hardware.graphics = {
      enable = true;
      enable32Bit = true;
    };

    services.xserver.videoDrivers = mkMerge [
      (mkIf config.dotfiles.hardware.graphics.nvidia [ "nvidia" ])
      (mkIf config.dotfiles.hardware.graphics.amd [ "amdgpu" ])
    ];

    hardware.nvidia = mkIf config.dotfiles.hardware.graphics.nvidia {
      modesetting.enable = true;
      powerManagement.enable = false;
      powerManagement.finegrained = false;
      open = false;
      nvidiaSettings = true;
    };

    # Audio
    security.rtkit.enable = mkIf config.dotfiles.hardware.audio.enable true;

    services.pulseaudio.enable = mkIf (config.dotfiles.hardware.audio.enable && !config.dotfiles.hardware.audio.pipewire) true;

    services.pipewire = mkIf (config.dotfiles.hardware.audio.enable && config.dotfiles.hardware.audio.pipewire) {
      enable = true;
      alsa.enable = true;
      alsa.support32Bit = true;
      pulse.enable = true;
    };

    # Bluetooth
    hardware.bluetooth = mkIf config.dotfiles.hardware.bluetooth {
      enable = true;
      powerOnBoot = true;
    };

    services.blueman.enable = mkIf (config.dotfiles.hardware.bluetooth && config.dotfiles.features.desktop) true;

    # Printing
    services.printing.enable = mkIf config.dotfiles.hardware.printing true;
    services.avahi = mkIf config.dotfiles.hardware.printing {
      enable = true;
      nssmdns4 = true;
      openFirewall = true;
    };
  };
}