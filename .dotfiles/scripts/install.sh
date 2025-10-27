#!/usr/bin/env bash

set -e

# Colors
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
PURPLE='\033[0;35m'
CYAN='\033[0;36m'
NC='\033[0m' # No Color

print_header() {
    echo -e "${PURPLE}"
    echo "╔═══════════════════════════════════════╗"
    echo "║          🏠 DOTFILES INSTALLER         ║"
    echo "║        Modular NixOS Configuration    ║"
    echo "╚═══════════════════════════════════════╝"
    echo -e "${NC}"
}

print_status() {
    echo -e "${BLUE}[INFO]${NC} $1"
}

print_success() {
    echo -e "${GREEN}[SUCCESS]${NC} $1"
}

print_warning() {
    echo -e "${YELLOW}[WARNING]${NC} $1"
}

print_error() {
    echo -e "${RED}[ERROR]${NC} $1"
}

print_step() {
    echo -e "${CYAN}[STEP]${NC} $1"
}

check_requirements() {
    print_step "Checking requirements..."

    if ! command -v nix &> /dev/null; then
        print_error "Nix is not installed. Please install Nix first."
        exit 1
    fi

    if [[ ! -f /etc/os-release ]] || ! grep -q "ID=nixos" /etc/os-release; then
        print_warning "This script is designed for NixOS but can work on other systems with Nix."
        read -p "Continue anyway? (y/N): " -n 1 -r
        echo
        if [[ ! $REPLY =~ ^[Yy]$ ]]; then
            exit 1
        fi
    fi

    print_success "Requirements check passed"
}

enable_flakes() {
    print_step "Enabling Nix flakes..."

    if nix flake --help &> /dev/null; then
        print_success "Nix flakes already enabled"
        return
    fi

    sudo mkdir -p /etc/nix
    if ! grep -q "experimental-features" /etc/nix/nix.conf 2>/dev/null; then
        echo "experimental-features = nix-command flakes" | sudo tee -a /etc/nix/nix.conf
        print_success "Nix flakes enabled"
    else
        print_success "Nix flakes already configured"
    fi
}

setup_dotfiles() {
    print_step "Setting up dotfiles repository..."

    DOTFILES_DIR="$HOME/.dotfiles"

    if [[ ! -d "$DOTFILES_DIR" ]]; then
        print_error "Dotfiles directory not found at $DOTFILES_DIR"
        exit 1
    fi

    cd "$DOTFILES_DIR"

    # Copy hardware configuration if needed
    HOSTNAME=$(hostname)
    HOST_DIR="./hosts/$HOSTNAME"

    if [[ ! -d "$HOST_DIR" ]]; then
        print_status "Creating host configuration for $HOSTNAME..."
        mkdir -p "$HOST_DIR"
        cp ./hosts/nixos/default.nix "$HOST_DIR/"
    fi

    if [[ ! -f "$HOST_DIR/hardware-configuration.nix" ]] && [[ -f "/etc/nixos/hardware-configuration.nix" ]]; then
        print_status "Copying hardware configuration..."
        cp /etc/nixos/hardware-configuration.nix "$HOST_DIR/"
    fi

    print_success "Dotfiles setup complete"
}

show_configuration_menu() {
    echo -e "\n${BLUE}Available NixOS Configurations:${NC}"
    echo "╔════════════════════════════════════════════════════════════╗"
    echo "║  Configuration  │  Description                             ║"
    echo "╠════════════════════════════════════════════════════════════╣"
    echo "║  1. minimal     │  Basic system with essential tools      ║"
    echo "║  2. desktop     │  Desktop environment (KDE Plasma)       ║"
    echo "║  3. development │  Development tools and environment      ║"
    echo "║  4. complete    │  Full configuration with all features   ║"
    echo "╚════════════════════════════════════════════════════════════╝"
    echo ""
    echo "Other options:"
    echo "  h. Install Home Manager configuration"
    echo "  s. Setup only (no installation)"
    echo "  q. Quit"
    echo ""
}

install_nixos_config() {
    local config=$1
    local hostname=${2:-$(hostname)}

    print_step "Installing NixOS configuration: $config for host: $hostname"

    cd "$HOME/.dotfiles"

    # Build first to check for errors
    print_status "Building configuration..."
    if ! sudo nixos-rebuild build --flake ".#$config"; then
        print_error "Build failed. Please check the configuration."
        return 1
    fi

    # Switch to the new configuration
    print_status "Switching to new configuration..."
    if sudo nixos-rebuild switch --flake ".#$config"; then
        print_success "Successfully switched to $config configuration!"
        print_status "You may need to restart for all changes to take effect."
    else
        print_error "Failed to switch configuration"
        return 1
    fi
}

install_home_manager() {
    local username=${1:-$USER}
    local hostname=${2:-$(hostname)}

    print_step "Installing Home Manager configuration for $username@$hostname"

    cd "$HOME/.dotfiles"

    # Check if home-manager is available
    if ! command -v home-manager &> /dev/null; then
        print_status "Installing Home Manager..."
        nix run home-manager/master -- init --switch
    fi

    # Switch to home configuration
    if home-manager switch --flake ".#$username@$hostname"; then
        print_success "Successfully installed Home Manager configuration!"
    else
        print_error "Failed to install Home Manager configuration"
        return 1
    fi
}

create_management_aliases() {
    print_step "Creating management aliases..."

    local bashrc="$HOME/.bashrc"
    local aliases="
# Dotfiles management aliases
alias dots='cd ~/.dotfiles'
alias dots-build='cd ~/.dotfiles && sudo nixos-rebuild build --flake .'
alias dots-switch='cd ~/.dotfiles && sudo nixos-rebuild switch --flake .'
alias dots-home='cd ~/.dotfiles && home-manager switch --flake .'
alias dots-update='cd ~/.dotfiles && nix flake update'
alias dots-clean='sudo nix-collect-garbage -d'
alias dots-generations='sudo nix-env --list-generations --profile /nix/var/nix/profiles/system'
"

    if ! grep -q "# Dotfiles management aliases" "$bashrc" 2>/dev/null; then
        echo "$aliases" >> "$bashrc"
        print_success "Management aliases added to ~/.bashrc"
    else
        print_success "Management aliases already exist"
    fi
}

main() {
    print_header

    check_requirements
    enable_flakes
    setup_dotfiles
    create_management_aliases

    if [[ $# -gt 0 ]]; then
        # Non-interactive mode
        case $1 in
            minimal|desktop|development|complete)
                install_nixos_config "$1"
                ;;
            home)
                install_home_manager
                ;;
            setup)
                print_success "Setup complete!"
                ;;
            *)
                print_error "Unknown configuration: $1"
                echo "Available: minimal, desktop, development, complete, home, setup"
                exit 1
                ;;
        esac
        return
    fi

    # Interactive mode
    while true; do
        show_configuration_menu
        read -p "Select an option: " choice

        case $choice in
            1)
                install_nixos_config "minimal"
                break
                ;;
            2)
                install_nixos_config "desktop"
                break
                ;;
            3)
                install_nixos_config "development"
                break
                ;;
            4)
                install_nixos_config "complete"
                break
                ;;
            h|H)
                install_home_manager
                break
                ;;
            s|S)
                print_success "Setup complete! Use the following commands to manage your system:"
                echo ""
                echo "  dots-switch     # Apply NixOS configuration"
                echo "  dots-home       # Apply Home Manager configuration"
                echo "  dots-update     # Update flake inputs"
                echo "  dots-clean      # Clean old generations"
                echo ""
                break
                ;;
            q|Q)
                print_status "Installation cancelled."
                exit 0
                ;;
            *)
                print_error "Invalid option. Please try again."
                ;;
        esac
    done

    print_success "🎉 Installation complete!"
    echo -e "\n${CYAN}Next steps:${NC}"
    echo "1. Restart your shell: exec \$SHELL"
    echo "2. Use 'dots-*' commands to manage your configuration"
    echo "3. Edit ~/.dotfiles/hosts/$(hostname)/default.nix to customize"
    echo "4. Edit ~/.dotfiles/users/$USER/nixos.nix for user settings"
}

# Run main function with all arguments
main "$@"