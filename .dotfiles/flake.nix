{
  description = "Supreeth's NixOS & Home Manager Configuration";

  inputs = {
    nixpkgs.url = "github:NixOS/nixpkgs/nixos-unstable";
    nixpkgs-stable.url = "github:NixOS/nixpkgs/nixos-24.05";

    home-manager = {
      url = "github:nix-community/home-manager";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    # Flake utilities
    flake-utils.url = "github:numtide/flake-utils";
    flake-parts.url = "github:hercules-ci/flake-parts";

    # Desktop & Wayland
    hyprland.url = "github:hyprwm/Hyprland";
    hyprland-plugins.url = "github:hyprwm/hyprland-plugins";
    hy3.url = "github:outfoxxed/hy3";

    # Development
    devshell.url = "github:numtide/devshell";

    # Security
    agenix.url = "github:ryantm/agenix";
    agenix-shell.url = "github:aciceri/agenix-shell";

    # System
    disko.url = "github:nix-community/disko";
    nixos-hardware.url = "github:NixOS/nixos-hardware/master";

    # Theming
    stylix.url = "github:danth/stylix";

    # Editor
    nvf.url = "github:NotAShelf/nvf";
    nix4nvchad.url = "github:nix-community/nix4nvchad";

    # Utilities
    nix-index-database.url = "github:nix-community/nix-index-database";
    treefmt-nix.url = "github:numtide/treefmt-nix";
    xremap-flake.url = "github:xremap/nix-flake";

    # Follow nixpkgs for consistency
    hyprland.inputs.nixpkgs.follows = "nixpkgs";
    devshell.inputs.nixpkgs.follows = "nixpkgs";
    agenix.inputs.nixpkgs.follows = "nixpkgs";
    disko.inputs.nixpkgs.follows = "nixpkgs";
    stylix.inputs.nixpkgs.follows = "nixpkgs";
    nvf.inputs.nixpkgs.follows = "nixpkgs";
    nix-index-database.inputs.nixpkgs.follows = "nixpkgs";
    treefmt-nix.inputs.nixpkgs.follows = "nixpkgs";
    xremap-flake.inputs.nixpkgs.follows = "nixpkgs";
  };

  outputs = inputs@{ self, nixpkgs, home-manager, flake-parts, ... }:
    flake-parts.lib.mkFlake { inherit inputs; } {
      imports = [
        ./lib/flake-module.nix
      ];

      systems = [ "x86_64-linux" "aarch64-linux" ];

      perSystem = { config, self', inputs', pkgs, system, ... }: {
        # Development shell
        devShells.default = pkgs.mkShell {
          buildInputs = with pkgs; [
            nixos-rebuild
            home-manager
            git
            vim
            alejandra # Nix formatter
            nil # Nix LSP
          ];

          shellHook = ''
            echo "🏠 Welcome to your dotfiles environment!"
            echo ""
            echo "Available commands:"
            echo "  just --list              # Show all available commands"
            echo "  just build <host>        # Build NixOS configuration"
            echo "  just switch <host>       # Switch NixOS configuration"
            echo "  just home                # Switch Home Manager configuration"
            echo "  just update              # Update flake inputs"
            echo "  just clean               # Clean old generations"
            echo ""
          '';
        };

        # Packages for management
        packages = {
          # Installer script
          install = pkgs.writeShellScript "dotfiles-install" ''
            set -e

            DOTFILES_DIR="$HOME/.dotfiles"

            if [ ! -d "$DOTFILES_DIR" ]; then
              echo "Error: ~/.dotfiles not found"
              exit 1
            fi

            cd "$DOTFILES_DIR"

            echo "🚀 Installing dotfiles configuration..."

            # Enable flakes if needed
            if ! nix flake --help &> /dev/null; then
              echo "Enabling Nix flakes..."
              sudo mkdir -p /etc/nix
              echo "experimental-features = nix-command flakes" | sudo tee -a /etc/nix/nix.conf
            fi

            # Copy hardware configuration if it doesn't exist
            if [ ! -f "./hosts/$(hostname)/hardware-configuration.nix" ]; then
              echo "Setting up host configuration for $(hostname)..."
              mkdir -p "./hosts/$(hostname)"
              if [ -f "/etc/nixos/hardware-configuration.nix" ]; then
                cp /etc/nixos/hardware-configuration.nix "./hosts/$(hostname)/"
              fi
            fi

            echo "✅ Setup complete! Use 'just --list' to see available commands."
          '';

          # Management commands
          switch = pkgs.writeShellScript "dotfiles-switch" ''
            HOST=''${1:-$(hostname)}
            echo "🔄 Switching to configuration for $HOST..."
            sudo nixos-rebuild switch --flake ~/.dotfiles#$HOST
          '';

          home = pkgs.writeShellScript "dotfiles-home" ''
            echo "🏠 Switching Home Manager configuration..."
            home-manager switch --flake ~/.dotfiles#$USER@$(hostname)
          '';

          update = pkgs.writeShellScript "dotfiles-update" ''
            echo "📦 Updating flake inputs..."
            cd ~/.dotfiles
            nix flake update
          '';
        };
      };

      flake = {
        # Import our configurations
        nixosConfigurations = import ./hosts inputs;
        homeConfigurations = import ./users inputs;

        # Templates for creating new configurations
        templates = {
          host = {
            path = ./templates/host;
            description = "Template for a new NixOS host configuration";
          };
          user = {
            path = ./templates/user;
            description = "Template for a new Home Manager user configuration";
          };
        };

        # Overlays
        overlays = import ./lib/overlays.nix inputs;

        # Modules that can be imported by other flakes
        nixosModules = import ./modules/nixos;
        homeManagerModules = import ./modules/home-manager;
      };
    };
}