inputs: {
  default = final: prev: {
    # Custom packages and overrides go here

    # Example: Add unstable packages to stable
    unstable = import inputs.nixpkgs {
      system = prev.system;
      config.allowUnfree = true;
    };

    # Custom scripts
    dotfiles-manager = prev.writeShellScriptBin "dotfiles" ''
      case $1 in
        "switch")
          sudo nixos-rebuild switch --flake ~/.dotfiles#''${2:-$(hostname)}
          ;;
        "home")
          home-manager switch --flake ~/.dotfiles#$USER@$(hostname)
          ;;
        "update")
          cd ~/.dotfiles && nix flake update
          ;;
        "clean")
          sudo nix-collect-garbage -d
          ;;
        *)
          echo "Usage: dotfiles {switch|home|update|clean} [hostname]"
          ;;
      esac
    '';
  };
}