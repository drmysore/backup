#!/usr/bin/env bash

set -e

# Colors
GREEN='\033[0;32m'
BLUE='\033[0;34m'
YELLOW='\033[1;33m'
NC='\033[0m'

print_status() {
    echo -e "${BLUE}[INFO]${NC} $1"
}

print_success() {
    echo -e "${GREEN}[SUCCESS]${NC} $1"
}

print_warning() {
    echo -e "${YELLOW}[WARNING]${NC} $1"
}

DOTFILES_DIR="$HOME/.dotfiles"
HOSTNAME=$(hostname)

print_status "Migrating existing configurations to dotfiles..."

# Create host directory
mkdir -p "$DOTFILES_DIR/hosts/$HOSTNAME"

# Copy hardware configuration
if [[ -f "/etc/nixos/hardware-configuration.nix" ]]; then
    cp "/etc/nixos/hardware-configuration.nix" "$DOTFILES_DIR/hosts/$HOSTNAME/"
    print_success "Copied hardware configuration"
fi

# Copy existing configuration for reference
if [[ -f "/etc/nixos/configuration.nix" ]]; then
    cp "/etc/nixos/configuration.nix" "$DOTFILES_DIR/hosts/$HOSTNAME/old-configuration.nix"
    print_success "Copied old configuration for reference"
fi

# Copy WiFi patch if it exists
if [[ -f "$HOME/wifi-patch.nix" ]]; then
    cp "$HOME/wifi-patch.nix" "$DOTFILES_DIR/hosts/$HOSTNAME/"
    print_success "Copied WiFi patch configuration"
fi

# Import existing nixos-config if it exists
if [[ -d "$HOME/src/nixos-config" ]]; then
    print_status "Found existing nixos-config, creating reference..."
    mkdir -p "$DOTFILES_DIR/imported"
    cp -r "$HOME/src/nixos-config" "$DOTFILES_DIR/imported/"
    print_warning "Existing nixos-config copied to imported/ for reference"
    print_warning "You may want to manually integrate specific modules"
fi

print_success "Migration complete!"
print_status "Next steps:"
echo "1. Review $DOTFILES_DIR/hosts/$HOSTNAME/default.nix"
echo "2. Check $DOTFILES_DIR/users/supreeth/nixos.nix"
echo "3. Run: cd ~/.dotfiles && ./scripts/install.sh"