# Utility functions for the setup process

# Colors for output
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
NC='\033[0m' # No Color

# Logging functions
log_info() {
    echo -e "${BLUE}[INFO]${NC} $1"
}

log_success() {
    echo -e "${GREEN}[SUCCESS]${NC} $1"
}

log_warning() {
    echo -e "${YELLOW}[WARNING]${NC} $1"
}

log_error() {
    echo -e "${RED}[ERROR]${NC} $1"
}

# Check if command exists
command_exists() {
    command -v "$1" >/dev/null 2>&1
}

# Check if distrobox is installed
check_distrobox() {
    if ! command_exists distrobox; then
        log_error "Distrobox is not installed. Please install it first."
        log_info "On NixOS, add 'distrobox' to your system packages or run: nix-shell -p distrobox"
        exit 1
    fi
}

# Check if podman/docker is available
check_container_runtime() {
    if ! command_exists podman && ! command_exists docker; then
        log_error "Neither Podman nor Docker is available. Please install one of them."
        log_info "On NixOS, add 'podman' to your system packages or run: nix-shell -p podman"
        exit 1
    fi
}

# Clean up function
cleanup_container() {
    local container_name="$1"
    if distrobox list | grep -q "$container_name"; then
        log_warning "Removing existing container: $container_name"
        distrobox rm "$container_name" --force
    fi
}
