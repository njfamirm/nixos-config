# Dynamic Apps Setup for NixOS

This is a modular setup system for installing development applications in a Distrobox container. The system is now organized into separate files for better maintainability and readability.

## File Structure

```
/etc/nixos/dev-setup/
├── init.sh
├── container-setup.sh           # Script that runs inside the container
├── utils.sh               # Utility functions and logging
└── README-dynamic-apps.md       # This documentation
```

## Features

### Applications Installed
- **Zoxide** - Smart directory jumping
- **1bash** - Enhanced bash configuration
- **NVM + Node.js LTS** - Node version manager with latest LTS
- **Google Chrome** - Web browser with WebRTC features
- **VS Code** - Code editor
- **GitHub CLI** - Command-line interface for GitHub
- **Warp Terminal** - Modern terminal application

### Performance Optimizations
- **Smart Caching**: Downloads are cached locally to speed up reinstallations
- **Skip Logic**: Applications are only installed if not already present
- **APT Caching**: Host system's APT cache is shared with container
- **Parallel Downloads**: Optimized for faster package installation
- **Retry Logic**: Automatic retries for failed downloads

### Improvements Over Original
- **Modular Design**: Separated concerns into different files
- **Better Logging**: Color-coded output with clear status messages
- **Error Handling**: Proper error checking and graceful failures
- **Pre-flight Checks**: Validates dependencies before starting
- **Clean Installation**: Option to start fresh with `--clean` flag
- **Utility Functions**: Reusable components for maintenance
- **Installation Caching**: Faster subsequent runs with cached downloads

## Usage

### Interactive Installation (Recommended)
Run the container setup script directly for an interactive menu:

```bash
# Enter the container first
distrobox enter dev-environment

# Then run the interactive setup
/tmp/container-setup.sh
```

This will present you with a menu to select which packages to install:
- Prerequisites (wget, git, curl, vim)
- Zoxide (smart cd command)
- 1bash (bash enhancement)
- NVM & Node.js LTS
- Google Chrome
- VS Code
- GitHub CLI
- Warp Terminal
- Install All
- Exit

### Automatic Installation
```bash
chmod +x /etc/nixos/dev-setup/init.sh
sudo /etc/nixos/dev-setup/init.sh
```

### Clean Installation (removes existing container)
```bash
sudo /etc/nixos/dev-setup/init.sh --clean
```

### Cached Installation (fast subsequent runs)
```bash
sudo /etc/nixos/dev-setup/init.sh
# Second run will skip already installed applications
```

### Using the Applications
After installation, applications will appear in your application menu with the prefix `dev-environment-`.

### Cache Management
- Downloads are cached in `~/.cache/distrobox-apps/`
- APT cache is shared from host system
- Use `--clean` to clear all caches and reinstall everything

### Performance Tips
- First run downloads and caches everything (~5-10 minutes)
- Subsequent runs complete in ~30 seconds if apps are already installed
- Cache persists between container recreations
- Use `--clean` only when you need to update applications

### Using Node.js/NVM
```bash
# Enter the development container
distrobox enter dev-environment

# Use Node.js (NVM is automatically loaded)
node --version
npm --version
nvm list
```

## Benefits of This Approach

1. **Maintainability**: Each component is in its own file
2. **Readability**: No more escaped quotes and complex string concatenation
3. **Debugging**: Easier to test individual components
4. **Extensibility**: Simple to add new applications or features
5. **Reusability**: Utility functions can be used in other scripts
6. **Documentation**: Clear separation of concerns
