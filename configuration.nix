# /etc/nixos/configuration.nix

{ config, lib, pkgs, ... }:

{
  imports = [ ./hardware-configuration.nix ];

  # Bootloader
  boot.loader.systemd-boot.enable = true;
  boot.loader.efi.canTouchEfiVariables = true;

  # Networking
  networking.hostName = "nexim-1";
  networking.networkmanager.enable = true;
  networking.proxy.default = "http://192.168.1.160:1081";

  # Nix settings
  nix.settings.experimental-features = [ "nix-command" "flakes" ];
  nixpkgs.config.allowUnfree = true;

  # Timezone
  time.timeZone = "Asia/Tehran";

  services.xserver = {
    enable = true;
    # Enable the full GNOME desktop environment
    desktopManager.gnome.enable = true;
    displayManager.gdm.enable = true;

    # Keyboard layout settings remain here
    # xkb = {
    #   layout = "us,ir";
    #   options = "grp:alt_shift_toggle";
    # };
  };


  # But immediately disable the extra application sets
  services.gnome.core-apps.enable = false;
  services.gnome.core-developer-tools.enable = false;
  services.gnome.games.enable = false;

  # And exclude a few other non-essential packages
  environment.gnome.excludePackages = with pkgs; [
    gnome-tour
    gnome-user-docs
    xterm
  ];

  # Fonts
  fonts.packages = with pkgs; [
    monaspace
    vazir-fonts
  ];

  # Sound
  services.pipewire = {
    enable = true;
    pulse.enable = true;
  };

  # Enable Docker and add user to Docker group (for Distrobox)
  virtualisation.docker.enable = true;
  
  # User account
  users.users.nexim-1 = {
    isNormalUser = true;
    extraGroups = [ "wheel" "docker" ];
  };

  # System packages
  environment.systemPackages = with pkgs; [
    vim
    wget
    git
    curl
    btop
    tree
    distrobox
    
    # We now only need to explicitly add packages that were disabled
    # by `services.gnome.core-apps.enable = false;` if we still want them.
    nautilus # The file manager
    file-roller # GNOME archive manager for extracting ZIP and other archives

    # User customizations like tweaks and extensions are kept
    gnome-tweaks
    gnomeExtensions.auto-move-windows
    gnomeExtensions.blur-my-shell
    gnomeExtensions.clipboard-indicator
    gnomeExtensions.dash-to-dock
    gnomeExtensions.persian-calendar
    gnomeExtensions.user-themes
  ];

  # SSH service
  services.openssh.enable = true;
  networking.firewall.allowedTCPPorts = [ 22 ];

  # Home Manager setup
  home-manager.users."nexim-1" = {
    nixpkgs.config.allowUnfree = true;
    imports = [ ./home.nix ];
  };

  # System state version
  system.stateVersion = "25.05";
}
