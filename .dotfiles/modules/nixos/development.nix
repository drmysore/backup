{ config, lib, pkgs, ... }:

with lib;

{
  options.dotfiles.development = {
    enable = mkEnableOption "development tools and environment";

    languages = {
      python = mkEnableOption "Python development";
      rust = mkEnableOption "Rust development";
      go = mkEnableOption "Go development";
      node = mkEnableOption "Node.js development";
      java = mkEnableOption "Java development";
    };

    editors = {
      vscode = mkEnableOption "Visual Studio Code";
      neovim = mkEnableOption "Neovim";
    };

    tools = {
      git = mkEnableOption "Git version control";
      docker = mkEnableOption "Docker containerization";
      bazel = mkEnableOption "Bazel build system";
    };
  };

  config = mkIf config.dotfiles.development.enable {
    # Development packages
    environment.systemPackages = with pkgs; [
      # Version control
      git
      gh

      # Build tools
      gcc
      gnumake
      cmake

      # Text processing
      jq
      yq-go

      # Network tools
      curl
      wget

    ] ++ (optionals config.dotfiles.development.languages.python [
      python3
      python3Packages.pip
      python3Packages.virtualenv
      ruff
    ]) ++ (optionals config.dotfiles.development.languages.rust [
      rustc
      cargo
      rust-analyzer
      rustfmt
      clippy
    ]) ++ (optionals config.dotfiles.development.languages.go [
      go
      gopls
      gotools
    ]) ++ (optionals config.dotfiles.development.languages.node [
      nodejs
      yarn
      pnpm
      nodePackages.npm  # npm comes from nodePackages
    ]) ++ (optionals config.dotfiles.development.languages.java [
      openjdk
      maven
      gradle
    ]) ++ (optionals config.dotfiles.development.editors.vscode [
      vscode
    ]) ++ (optionals config.dotfiles.development.editors.neovim [
      neovim
    ]) ++ (optionals config.dotfiles.development.tools.bazel [
      bazel
      bazelisk
    ]);

    # Git configuration
    programs.git = mkIf config.dotfiles.development.tools.git {
      enable = true;
    };

    # Development services
    virtualisation.docker.enable = mkIf config.dotfiles.development.tools.docker true;

    # Environment variables for development
    environment.variables = {
      EDITOR = mkIf config.dotfiles.development.editors.neovim "nvim";
    };

    # Shell aliases for development
    environment.shellAliases = {
      l = "ls -alh";
      ll = "ls -l";
      la = "ls -la";
      ".." = "cd ..";
      "..." = "cd ../../";
    };
  };
}