# 🏠 Dotfiles - Modular NixOS & Home Manager Configuration

A comprehensive, modular, and configurable NixOS and Home Manager setup using Nix flakes.

## ✨ Features

- **🧩 Modular Design**: Easily mix and match system components
- **🚀 Multiple Presets**: Minimal, Desktop, Development, and Complete configurations
- **🎯 Host-Specific**: Different configurations for different machines
- **👤 User-Specific**: Per-user Home Manager configurations
- **🔧 Highly Configurable**: Toggle features on/off with simple options
- **📦 Flake-Based**: Modern Nix flakes for reproducible builds
- **🛠️ Easy Management**: Simple commands for common operations

## 📁 Directory Structure

```
~/.dotfiles/
├── flake.nix                    # Main flake configuration
├── Justfile                     # Task runner for common commands
├── README.md                    # This file
├──
├── hosts/                       # Host-specific configurations
│   ├── default.nix             # Host configurations registry
│   └── nixos/                  # Default host configuration
│       ├── default.nix         # Host-specific settings
│       └── hardware-configuration.nix
│
├── users/                       # User-specific configurations
│   ├── default.nix             # User configurations registry
│   └── supreeth/               # User-specific configs
│       └── nixos.nix           # Home Manager config for supreeth@nixos
│
├── modules/                     # Reusable modules
│   ├── nixos/                  # NixOS system modules
│   │   ├── boot.nix            # Boot configuration
│   │   ├── hardware.nix        # Hardware support
│   │   ├── networking.nix      # Network configuration
│   │   ├── users.nix           # User management
│   │   ├── security.nix        # Security settings
│   │   ├── development.nix     # Development tools
│   │   ├── virtualization.nix  # Docker/Libvirt
│   │   ├── desktop/            # Desktop environments
│   │   ├── wayland/            # Wayland support
│   │   └── presets/            # Predefined configurations
│   │       ├── minimal.nix     # Basic system
│   │       ├── desktop.nix     # Desktop environment
│   │       ├── development.nix # Development workstation
│   │       └── complete.nix    # Full-featured system
│   └── home-manager/           # Home Manager modules
│       ├── options.nix         # User configuration options
│       └── ...                 # Program-specific configs
│
├── lib/                         # Shared libraries and utilities
│   ├── options.nix             # Global configuration options
│   ├── overlays.nix            # Nixpkgs overlays
│   └── flake-module.nix        # Flake configuration helpers
│
└── scripts/                     # Management scripts
    └── install.sh              # Installation script
```

## 🚀 Quick Start

### 1. Clone or Setup

If you already have this in `~/.dotfiles`, you're ready to go. Otherwise:

```bash
# If cloning from a repository:
git clone <your-repo> ~/.dotfiles
cd ~/.dotfiles
```

### 2. Install

Run the interactive installer:

```bash
./scripts/install.sh
```

Or install a specific configuration directly:

```bash
./scripts/install.sh minimal     # Basic system
./scripts/install.sh desktop     # Desktop environment
./scripts/install.sh development # Development setup
./scripts/install.sh complete    # Full configuration
./scripts/install.sh home        # Home Manager only
./scripts/install.sh setup       # Setup only (no installation)
```

### 3. Management Commands

After installation, use these commands to manage your system:

```bash
# Using the Justfile (recommended)
just switch          # Apply NixOS configuration
just home            # Apply Home Manager configuration
just update          # Update flake inputs
just clean           # Clean old generations

# Or use the aliases added to your shell
dots-switch          # Apply NixOS configuration
dots-home            # Apply Home Manager configuration
dots-update          # Update flake inputs
dots-clean           # Clean old generations
```

## 🎛️ Configuration Presets

### Minimal
- Basic NixOS system with essential tools
- NetworkManager for networking
- WiFi optimizations included
- Perfect for servers or minimal setups

### Desktop
- Everything from Minimal
- KDE Plasma 6 desktop environment
- Audio support (PipeWire)
- Basic desktop applications
- Printing and Bluetooth support

### Development
- Everything from Desktop
- Development tools (Python, Rust, Go, Node.js)
- Docker and containerization
- VSCode and development editors
- Version control tools

### Complete
- Everything from Development
- Wayland/Hyprland support
- Gaming tools (Steam, Lutris)
- Media creation tools
- System monitoring and network tools
- Hardware acceleration

## ⚙️ Customization

### Host-Specific Configuration

Edit your host configuration:

```bash
just edit-host nixos  # or your hostname
# Opens ~/.dotfiles/hosts/nixos/default.nix
```

Example host configuration:

```nix
{ config, pkgs, ... }:

{
  # Host-specific settings
  dotfiles = {
    system = {
      hostname = "my-laptop";
      timezone = "America/New_York";
    };

    features = {
      desktop = true;
      development = true;
      wifi-optimization = true;
    };

    hardware = {
      nvidia = true;  # Enable NVIDIA drivers
      bluetooth = true;
    };
  };

  # Host-specific packages
  environment.systemPackages = with pkgs; [
    # Add any host-specific packages
  ];
}
```

### User-Specific Configuration

Edit your user configuration:

```bash
just edit-user supreeth nixos
# Opens ~/.dotfiles/users/supreeth/nixos.nix
```

### Available Options

The configuration system provides many toggleable options:

#### System Features
- `dotfiles.features.desktop` - Enable desktop environment
- `dotfiles.features.development` - Enable development tools
- `dotfiles.features.wayland` - Enable Wayland/Hyprland
- `dotfiles.features.wifi-optimization` - Enable WiFi optimizations

#### Hardware Support
- `dotfiles.hardware.nvidia` - NVIDIA graphics drivers
- `dotfiles.hardware.amd` - AMD graphics drivers
- `dotfiles.hardware.bluetooth` - Bluetooth support
- `dotfiles.hardware.printing` - Printing support

#### Development Tools
- `dotfiles.development.languages.python` - Python development
- `dotfiles.development.languages.rust` - Rust development
- `dotfiles.development.languages.go` - Go development
- `dotfiles.development.languages.node` - Node.js development
- `dotfiles.development.tools.docker` - Docker containerization

### Creating New Configurations

#### New Host

```bash
just new-host laptop
# Creates hosts/laptop/ with default configuration
# Edit hosts/laptop/default.nix to customize
```

#### New User

```bash
just new-user john laptop
# Creates users/john/laptop.nix with default Home Manager config
```

## 🛠️ Common Tasks

### Switching Configurations

```bash
# Switch between presets
just switch desktop
just switch development
just switch complete

# Switch to host-specific configuration
just switch $(hostname)
```

### Managing Packages

```bash
# Search for packages
just search firefox
just search "python3"

# Show package information
just show firefox
```

### System Maintenance

```bash
# Update all inputs
just update

# Clean old generations
just clean

# Show system generations
just generations

# Rollback to previous generation
just rollback
```

### Development

```bash
# Enter development shell
just shell

# Format Nix files
just format

# Check flake for errors
just check

# Test configuration in VM
just vm desktop
```

## 🔍 Troubleshooting

### Common Issues

1. **Flakes not enabled**: The installer will enable them automatically
2. **Hardware configuration missing**: Run `just import-current` to copy from `/etc/nixos/`
3. **Build failures**: Check `just check` for syntax errors
4. **Permission errors**: Ensure you're using `sudo` for system operations

### Getting Help

```bash
# Show all available commands
just --list

# Check flake status
just info

# View system logs
journalctl -f

# Check service status
systemctl status <service-name>
```

### Rollback

If something goes wrong:

```bash
# Rollback NixOS
just rollback

# Or manually select generation
sudo nixos-rebuild switch --rollback

# Rollback Home Manager
home-manager generations
home-manager switch --generation <number>
```

## 🔄 Updating

### Update Flake Inputs

```bash
just update
```

### Update Specific Input

```bash
nix flake update nixpkgs
nix flake update home-manager
```

### Pin Specific Versions

Edit `flake.nix` to pin specific versions:

```nix
inputs = {
  nixpkgs.url = "github:NixOS/nixpkgs/nixos-24.05";  # Pin to specific branch
  # or
  nixpkgs.url = "github:NixOS/nixpkgs/abc123def456";  # Pin to specific commit
};
```

## 🎯 Advanced Usage

### Using Different Presets Per Host

```nix
# In hosts/laptop/default.nix
{
  imports = [
    ../../modules/nixos/presets/desktop.nix
  ];
}

# In hosts/workstation/default.nix
{
  imports = [
    ../../modules/nixos/presets/complete.nix
  ];
}
```

### Creating Custom Presets

Create a new preset in `modules/nixos/presets/custom.nix`:

```nix
{ pkgs, ... }:

{
  imports = [
    ./minimal.nix
    ../development.nix
  ];

  dotfiles = {
    features.development = true;
    development = {
      languages.python = true;
      languages.rust = true;
      tools.docker = true;
    };
  };

  # Custom packages
  environment.systemPackages = with pkgs; [
    # Your custom package list
  ];
}
```

### Integration with External Tools

The dotfiles work well with:

- **direnv**: Automatically activate development environments
- **cachix**: Binary caches for faster builds
- **deploy-rs**: Remote deployment
- **agenix**: Secret management

## 📝 Contributing

To add new modules or improve existing ones:

1. Follow the existing module structure
2. Add appropriate options in the options files
3. Test your changes with `just check`
4. Update documentation

## 📄 License

This configuration is provided as-is. Feel free to use and modify as needed.

---

**Happy Hacking! 🎉**