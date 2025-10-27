{ config, pkgs, ... }:

{
  # Home Manager configuration for supreeth@nixos
  home = {
    username = "supreeth";
    homeDirectory = "/home/supreeth";
    stateVersion = "25.05";
  };

  # Enable Home Manager
  programs.home-manager.enable = true;

  # User packages
  home.packages = with pkgs; [
    # Communication
    discord
    zoom-us

    # Development
    postman
    insomnia

    # Media
    spotify
    vlc

    # System tools
    htop
    btop
    tree
    fd
    ripgrep
    bat
    eza
    fzf
  ];

  # Git configuration
  programs.git = {
    enable = true;
    settings = {
      user.name = "supreeth";
      user.email = "supreeth@example.com";  # Change this
      init.defaultBranch = "main";
      push.default = "current";
      pull.rebase = false;
    };
  };

  # Allow unfree packages
  nixpkgs.config.allowUnfree = true;

  # Shell configuration
  programs.bash = {
    enable = true;
    enableCompletion = true;
    historyControl = [ "ignoredups" "ignorespace" ];

    shellAliases = {
      ll = "ls -alF";
      la = "ls -A";
      l = "ls -CF";
      ".." = "cd ..";
      "..." = "cd ../..";
      grep = "grep --color=auto";
      fgrep = "fgrep --color=auto";
      egrep = "egrep --color=auto";
    };

    bashrcExtra = ''
      # Custom bash configuration
      export EDITOR=vim
      export BROWSER=firefox

      # Dotfiles management
      alias dots='cd ~/.dotfiles'
      alias dotsup='cd ~/.dotfiles && nix flake update'
      alias dotsswitch='sudo nixos-rebuild switch --flake ~/.dotfiles'
      alias dotshome='home-manager switch --flake ~/.dotfiles'
    '';
  };

  # Terminal configuration
  programs.starship = {
    enable = true;
    settings = {
      add_newline = false;
      format = "$all$character";
      character = {
        success_symbol = "[➜](bold green)";
        error_symbol = "[➜](bold red)";
      };
    };
  };

  # Development tools
  programs.neovim = {
    enable = true;
    defaultEditor = true;
    viAlias = true;
    vimAlias = true;
  };

  # Firefox configuration (basic)
  programs.firefox = {
    enable = true;
    profiles.default = {
      name = "default";
      isDefault = true;
    };
  };
}