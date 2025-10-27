{ config, lib, pkgs, ... }:

with lib;

{
  options.dotfiles.virtualization = {
    docker = mkEnableOption "Docker containerization";
    libvirt = mkEnableOption "Libvirt virtualization";
    podman = mkEnableOption "Podman containerization";
  };

  config = mkMerge [
    (mkIf config.dotfiles.virtualization.docker {
      virtualisation.docker = {
        enable = true;
        enableOnBoot = true;
      };

      environment.systemPackages = with pkgs; [
        docker-compose
        docker-credential-helpers
      ];
    })

    (mkIf config.dotfiles.virtualization.libvirt {
      virtualisation.libvirtd = {
        enable = true;
        qemu = {
          package = pkgs.qemu_kvm;
          runAsRoot = false;
        };
      };

      environment.systemPackages = with pkgs; [
        virt-manager
        virt-viewer
        spice
        spice-gtk
        spice-protocol
        win-virtio
        win-spice
      ];
    })

    (mkIf config.dotfiles.virtualization.podman {
      virtualisation.podman = {
        enable = true;
        dockerCompat = true;
        defaultNetwork.settings.dns_enabled = true;
      };

      environment.systemPackages = with pkgs; [
        podman-compose
      ];
    })
  ];
}