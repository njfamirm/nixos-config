set -euo pipefail

# Configuration
CONTAINER_NAME="dev-environment"
IMAGE_NAME="ubuntu:latest"
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"

# Source utilities
source "$SCRIPT_DIR/utils.sh"

echo "--- 🚀 Setting up dynamic development applications container ---"

# Cleanup function for fresh start
cleanup_if_requested() {
    if [[ "${1:-}" == "--clean" ]]; then
        log_warning "Cleaning up existing container for fresh installation..."
        cleanup_container "$CONTAINER_NAME"
    fi
}

# Pre-flight checks
preflight_checks() {
    log_info "Running pre-flight checks..."
    check_distrobox
    check_container_runtime
    log_success "Pre-flight checks passed"
}

# Create container function
create_container() {
    if ! distrobox list | grep -q "$CONTAINER_NAME"; then
        log_info "Creating Distrobox container: $CONTAINER_NAME with image $IMAGE_NAME"
        distrobox create \
            --name "$CONTAINER_NAME" \
            --image "$IMAGE_NAME" \
            --additional-packages "systemd" \
            --init \
            --home "/home/$USER" \
            --additional-flags "\
                --env XDG_CURRENT_DESKTOP=GNOME \
                --env XDG_SESSION_DESKTOP=gnome \
                --env XDG_SESSION_TYPE=wayland \
                --env WAYLAND_DISPLAY=wayland-0 \
                --env DISPLAY=:0 \
                --volume /tmp/.X11-unix:/tmp/.X11-unix:rw \
                --volume /run/user/$(id -u)/wayland-0:/run/user/$(id -u)/wayland-0:rw \
                --device /dev/dri \
                --security-opt label=disable"
        log_success "Container created successfully"
    else
        log_info "Distrobox container '$CONTAINER_NAME' already exists. Skipping creation."
    fi
}

# Install applications function
install_applications() {
    log_info "Starting application installation inside container..."
    
    # Copy the container setup script to the container's tmp directory
    local container_script="/tmp/container-setup.sh"
    cat "$SCRIPT_DIR/container-setup.sh" | distrobox enter "$CONTAINER_NAME" -- bash -c "cat > $container_script && chmod +x $container_script"
    
    # Execute the container setup script in automatic mode
    if distrobox enter "$CONTAINER_NAME" -- bash "$container_script" --auto; then
        log_success "All applications installed successfully"
    else
        log_error "Application installation failed"
        exit 1
    fi
}

# Main execution
main() {
    cleanup_if_requested "$@"
    preflight_checks
    create_container
    install_applications
    
    echo ""
    log_success "=== Dynamic apps setup complete! ==="
    log_info "Applications are now available in your host system's application menu"
    log_info "To use NVM and Node.js: distrobox enter $CONTAINER_NAME"
    log_info "To clean install next time: $0 --clean"
}

main "$@"
