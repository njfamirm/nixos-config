# This script runs inside the distrobox container
set -euo pipefail

# Simple logging functions for container (no colors for compatibility)
log_info() {
    echo "[INFO] $1"
}

log_success() {
    echo "[SUCCESS] $1"
}

log_error() {
    echo "[ERROR] $1"
}

echo '=== Container Setup: Configuring APT Proxy ==='
configure_apt_proxy() {
    log_info 'Configuring APT proxy...'
    echo 'Acquire::http::Proxy "http://192.168.1.160:1081";' | sudo tee /etc/apt/apt.conf.d/95proxy
    echo 'Acquire::https::Proxy "http://192.168.1.160:1081";' | sudo tee -a /etc/apt/apt.conf.d/95proxy
    log_success 'APT proxy configured'
}

echo '=== Container Setup: Configuring APT Verbosity ==='
configure_apt_verbosity() {
    log_info 'Configuring APT for verbose output...'
    echo 'Dpkg::Progress-Fancy "1";' | sudo tee /etc/apt/apt.conf.d/99-verbose
    echo 'APT::Color "1";' | sudo tee -a /etc/apt/apt.conf.d/99-verbose
    log_success 'APT verbosity configured'
}
install_prerequisites() {
    log_info 'Updating apt cache and installing prerequisites...'
    sudo apt update
    sudo apt install -y wget git gpg apt-transport-https ca-certificates curl vim
    log_success 'Prerequisites installed'
}

echo '=== Container Setup: Installing Zoxide ==='
install_zoxide() {
    if ! command -v zoxide &> /dev/null; then
        log_info 'Installing zoxide...'
        curl -sS https://raw.githubusercontent.com/ajeetdsouza/zoxide/main/install.sh | bash
        
        # Add zoxide to shell configuration
        if [ -f "$HOME/.bashrc" ]; then
            echo 'eval "$(zoxide init bash)"' >> ~/.bashrc
            log_info 'Zoxide added to .bashrc'
        fi
        
        log_success 'Zoxide installed'
    else
        log_info 'Zoxide is already installed'
    fi
}

echo '=== Container Setup: Installing 1bash ==='
install_1bash() {
    log_info 'Installing 1bash...'
    export ONE_BASH="$HOME/1bash"
    
    # Install 1bash with error handling
    if bash <(curl "https://raw.githubusercontent.com/njfamirm/1bash/main/setup.sh"); then
        log_info '1bash installation completed'
        
        # Source bash_profile only if it exists and is readable
        if [ -f "$HOME/.bash_profile" ] && [ -r "$HOME/.bash_profile" ]; then
            # Use set +e to prevent script exit on sourcing errors
            set +e
            source ~/.bash_profile 2>/dev/null || log_info 'Note: .bash_profile sourcing had issues, but continuing...'
            set -e
        else
            log_info 'No .bash_profile found to source'
        fi
        
        log_success '1bash installed and configured'
    else
        log_error '1bash installation failed, but continuing with other installations...'
    fi
}

echo '=== Container Setup: Installing NVM and Node.js ==='
install_nvm() {
    # Check both possible NVM directories
    if [ ! -d "$HOME/.nvm" ] && [ ! -d "$HOME/.config/nvm" ]; then
        log_info 'Installing NVM...'
        curl -o- https://raw.githubusercontent.com/nvm-sh/nvm/master/install.sh | bash
        
        # Determine the correct NVM directory
        if [ -d "$HOME/.config/nvm" ]; then
            export NVM_DIR="$HOME/.config/nvm"
        else
            export NVM_DIR="$HOME/.nvm"
        fi
        
        # Load NVM in current shell
        [ -s "$NVM_DIR/nvm.sh" ] && source "$NVM_DIR/nvm.sh"
        [ -s "$NVM_DIR/bash_completion" ] && source "$NVM_DIR/bash_completion"

        # Install Node.js LTS
        nvm install --lts
        nvm use --lts
        nvm alias default 'lts/*'
        
        # Enable corepack
        corepack enable
        log_info 'Corepack enabled'
        
        log_success 'NVM installed with LTS Node.js and corepack enabled'
    else
        log_info 'NVM is already installed'
        # Load existing NVM installation
        if [ -d "$HOME/.config/nvm" ]; then
            export NVM_DIR="$HOME/.config/nvm"
        else
            export NVM_DIR="$HOME/.nvm"
        fi
        [ -s "$NVM_DIR/nvm.sh" ] && source "$NVM_DIR/nvm.sh"
        
        # Check if Node.js is installed, if not install LTS
        if ! nvm list | grep -q "v[0-9]"; then
            log_info 'Installing LTS Node.js with NVM...'
            nvm install --lts
            nvm use --lts
            nvm alias default 'lts/*'
            
            # Enable corepack
            corepack enable
            log_info 'Corepack enabled'
            
            log_success 'Node.js LTS installed and corepack enabled'
        else
            log_success 'Node.js is already available'
        fi
    fi
}

echo '=== Container Setup: Installing Google Chrome ==='
install_chrome() {
    if ! dpkg -s google-chrome-stable >/dev/null 2>&1; then
        log_info 'Installing Google Chrome...'
        wget --progress=bar:force -O - https://dl.google.com/linux/linux_signing_key.pub | sudo gpg --dearmor -o /usr/share/keyrings/google-chrome-keyring.gpg
        echo 'deb [arch=amd64 signed-by=/usr/share/keyrings/google-chrome-keyring.gpg] http://dl.google.com/linux/chrome/deb/ stable main' | sudo tee /etc/apt/sources.list.d/google-chrome.list
        sudo apt update
        sudo apt install -y google-chrome-stable
        distrobox-export --app google-chrome --extra-flags '--enable-features=WebRTCPipeWireCapturer'
        log_success 'Google Chrome installed and exported'
    else
        log_info 'Google Chrome is already installed'
    fi
}

echo '=== Container Setup: Installing VS Code ==='
install_vscode() {
    if ! dpkg -s code >/dev/null 2>&1; then
        log_info 'Installing VS Code...'
        
        # Install keyring support for GNOME environment
        sudo apt install -y gnome-keyring libsecret-1-0 libsecret-1-dev
        
        wget --progress=bar:force -O- https://packages.microsoft.com/keys/microsoft.asc | gpg --dearmor > packages.microsoft.gpg
        sudo install -D -o root -g root -m 644 packages.microsoft.gpg /etc/apt/keyrings/packages.microsoft.gpg
        echo 'deb [arch=amd64,arm64,armhf signed-by=/etc/apt/keyrings/packages.microsoft.gpg] https://packages.microsoft.com/repos/code stable main' | sudo tee /etc/apt/sources.list.d/vscode.list > /dev/null
        sudo apt update
        sudo apt install -y code
        distrobox-export --app code
        log_success 'VS Code installed and exported'
    else
        log_info 'VS Code is already installed'
    fi
}

echo '=== Container Setup: Installing Warp Terminal ==='
install_warp() {
    if ! dpkg -s warp-terminal >/dev/null 2>&1; then
        log_info 'Installing Warp Terminal dependencies...'
        sudo apt install -y libxkbcommon-x11-0 libxcb-xkb1
        
        log_info 'Downloading and installing Warp Terminal...'
        wget -O warp-terminal.deb "https://releases.warp.dev/stable/v0.2025.09.10.08.11.stable_01/warp-terminal_0.2025.09.10.08.11.stable.01_amd64.deb"
        sudo dpkg -i warp-terminal.deb || sudo apt install -f
        distrobox-export --app warp-terminal
        log_success 'Warp Terminal installed and exported'
        rm -f warp-terminal.deb
    else
        log_info 'Warp Terminal is already installed'
    fi
}

echo '=== Container Setup: Installing GitHub CLI ==='
install_gh() {
    if ! command -v gh &> /dev/null; then
        log_info 'Installing GitHub CLI...'
        curl -fsSL https://cli.github.com/packages/githubcli-archive-keyring.gpg | sudo dd of=/usr/share/keyrings/githubcli-archive-keyring.gpg \
        && sudo chmod go+r /usr/share/keyrings/githubcli-archive-keyring.gpg \
        && echo "deb [arch=$(dpkg --print-architecture) signed-by=/usr/share/keyrings/githubcli-archive-keyring.gpg] https://cli.github.com/packages stable main" | sudo tee /etc/apt/sources.list.d/github-cli.list > /dev/null \
        && sudo apt update \
        && sudo apt install gh -y
        log_success 'GitHub CLI installed'
    else
        log_info 'GitHub CLI is already installed'
    fi
}

echo '=== Container Setup: Installing FFmpeg ==='
install_ffmpeg() {
    if ! command -v ffmpeg &> /dev/null; then
        log_info 'Installing FFmpeg...'
        sudo apt install -y ffmpeg
        log_success 'FFmpeg installed'
    else
        log_info 'FFmpeg is already installed'
    fi
}

# Interactive menu for package selection
show_menu() {
    echo "========================================"
    echo "    Container Package Installer"
    echo "========================================"
    echo "Available packages to install:"
    echo ""
    echo "1) Prerequisites (wget, git, curl, vim)"
    echo "2) Zoxide (smart cd command)"
    echo "3) 1bash (bash enhancement)"
    echo "4) NVM & Node.js LTS"
    echo "5) Google Chrome"
    echo "6) VS Code"
    echo "7) GitHub CLI"
    echo "8) Warp Terminal"
    echo "9) FFmpeg (multimedia framework)"
    echo "10) Install All"
    echo "0) Exit"
    echo ""
    echo -n "Enter your choice (0-10): "
}

# Function to handle package selection
select_packages() {
    local selected_packages=()
    local choice

    while true; do
        show_menu
        read -r choice

        case $choice in
            1) selected_packages+=("prerequisites"); echo "Prerequisites selected" ;;
            2) selected_packages+=("zoxide"); echo "Zoxide selected" ;;
            3) selected_packages+=("1bash"); echo "1bash selected" ;;
            4) selected_packages+=("nvm"); echo "NVM & Node.js selected" ;;
            5) selected_packages+=("chrome"); echo "Google Chrome selected" ;;
            6) selected_packages+=("vscode"); echo "VS Code selected" ;;
            7) selected_packages+=("gh"); echo "GitHub CLI selected" ;;
            8) selected_packages+=("warp"); echo "Warp Terminal selected" ;;
            9) selected_packages+=("ffmpeg"); echo "FFmpeg selected" ;;
            10) selected_packages=("prerequisites" "zoxide" "1bash" "nvm" "chrome" "vscode" "gh" "warp" "ffmpeg"); echo "All packages selected" ;;
            0) break ;;
            *) echo "Invalid choice. Please enter 0-10." ;;
        esac

        if [[ $choice != "0" && $choice != "10" ]]; then
            echo -n "Add another package? (y/n): "
            read -r add_more
            if [[ $add_more != "y" && $add_more != "Y" ]]; then
                break
            fi
        elif [[ $choice == "10" ]]; then
            break
        fi
    done

    echo ""
    echo "Selected packages: ${selected_packages[*]}"
    echo ""

    # Execute installations
    for package in "${selected_packages[@]}"; do
        case $package in
            "prerequisites") install_prerequisites ;;
            "zoxide") install_zoxide ;;
            "1bash") install_1bash ;;
            "nvm") install_nvm ;;
            "chrome") install_chrome ;;
            "vscode") install_vscode ;;
            "gh") install_gh ;;
            "warp") install_warp ;;
            "ffmpeg") install_ffmpeg ;;
        esac
    done
}

# Main execution
main() {
    echo "Welcome to the interactive container setup!"
    echo ""

    # Check if running in non-interactive mode
    if [[ $# -gt 0 && $1 == "--auto" ]]; then
        log_info "Running in automatic mode..."
        configure_apt_proxy
        install_prerequisites
        install_zoxide
        install_1bash
        install_nvm
        install_chrome
        install_vscode
        install_gh
        install_ffmpeg
        install_warp
        log_success '=== Container Setup Complete ==='
    else
        # Interactive mode
        select_packages
        log_success '=== Interactive Setup Complete ==='
    fi
}

main "$@"
