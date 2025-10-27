{ pkgs, lib, ... }:

with lib;

{
  imports = [
    ./desktop.nix
    ../development.nix
    ../virtualization.nix
  ];

  dotfiles = {
    features = {
      desktop = mkDefault true;
      development = mkDefault true;
      wayland = mkDefault false;
      wifi-optimization = mkDefault true;
    };

    development = {
      enable = true;
      languages = {
        python = mkDefault true;
        rust = mkDefault true;
        go = mkDefault true;
        node = mkDefault true;
      };
      editors = {
        vscode = mkDefault true;
        neovim = mkDefault true;
      };
      tools = {
        git = mkDefault true;
        docker = mkDefault true;
        bazel = mkDefault true;
      };
    };
  };

  # Additional development packages
  environment.systemPackages = with pkgs; [
    docker-compose
    kubernetes
    kubectl
    postman
    dbeaver-bin
  ];

  # Enable networking for development
  dotfiles.networking = {
    tailscale.enable = true;
    firewall = {
      allowedTCPPorts = [ 3000 8000 8080 8443 ];
    };
  };
}