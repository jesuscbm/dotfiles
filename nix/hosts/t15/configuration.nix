# System configuration for the ThinkPad T15 Gen 1 (i5-10210U, Intel UHD, Intel CNVi WiFi).
# Desktop: niri + Dux Shell. User-level packages and dotfile links live in nix/home.
{ pkgs, ... }:
{
  imports = [ ./hardware-configuration.nix ];

  # ---------- Boot ----------
  # GRUB, not systemd-boot: the ESP shared with Windows is only ~96 MB, and systemd-boot copies
  # every kernel generation into it. GRUB reads kernels from /boot on the root partition.
  boot.loader = {
    efi = { canTouchEfiVariables = true; efiSysMountPoint = "/boot/efi"; };
    grub = {
      enable = true;
      efiSupport = true;
      device = "nodev";
      useOSProber = true; # adds Windows to the menu
      configurationLimit = 15;
    };
  };
  boot.kernelPackages = pkgs.linuxPackages_latest;
  time.hardwareClockInLocalTime = true; # Windows keeps the RTC in local time

  # ---------- Locale & network ----------
  networking.hostName = "t15";
  networking.networkmanager.enable = true;
  time.timeZone = "Europe/Madrid";
  i18n.defaultLocale = "en_US.UTF-8";
  console.keyMap = "es";
  services.xserver.xkb = { layout = "es"; model = "pc105"; }; # also used by niri's greeter
  services.resolved.enable = true;
  services.tailscale.enable = true;

  # ---------- Nix ----------
  nixpkgs.config.allowUnfree = true;
  nix.settings = {
    experimental-features = [ "nix-command" "flakes" ];
    auto-optimise-store = true;
    trusted-users = [ "root" "jesus" ];
  };
  # `nh os switch` rebuilds with readable progress and a diff; it also cleans old generations.
  programs.nh = {
    enable = true;
    flake = "/home/jesus/dotfiles";
    clean = { enable = true; dates = "weekly"; extraArgs = "--keep 10 --keep-since 14d"; };
  };
  # Per-project environments: `use flake` in a project's .envrc (replaces pyenv/nvm).
  programs.direnv = { enable = true; nix-direnv.enable = true; };
  # Lets prebuilt binaries (Mason LSPs, pip wheels, downloaded games) find a dynamic loader.
  programs.nix-ld.enable = true;
  programs.appimage = { enable = true; binfmt = true; }; # run .AppImage files directly

  # ---------- Secrets (sops-nix) ----------
  # Encrypted secrets go in ~/dotfiles/secrets/, so the repo can stay public. The machine's age
  # key is created on first boot at the path below. Example, once secrets/t15.yaml exists:
  #   sops.defaultSopsFile = ../../../secrets/t15.yaml;
  #   sops.secrets.nextdns-id = { };   # readable at /run/secrets/nextdns-id
  sops.age = {
    keyFile = "/var/lib/sops-nix/key.txt";
    generateKey = true;
    sshKeyPaths = [ ];
  };

  # ---------- Desktop ----------
  programs.niri.enable = true; # config: ~/dotfiles/niri/config.kdl
  programs.dux-shell.enable = true; # bar, launcher, notifications, lock, power menu, OSDs
  services.displayManager.dux-greeter = {
    enable = true;
    compositor.name = "niri";
    configHome = "/home/jesus"; # greeter reuses the shell's wallpaper and theme
  };
  environment.sessionVariables.NIXOS_OZONE_WL = "1"; # Electron/Chromium apps run natively on Wayland

  programs.thunar = {
    enable = true;
    plugins = with pkgs; [ thunar-archive-plugin thunar-media-tags-plugin thunar-volman ];
  };
  services.gvfs.enable = true; # trash, phones (MTP) and network shares in Thunar
  services.tumbler.enable = true; # thumbnails
  services.gnome.gnome-keyring.enable = true;
  programs.dconf.enable = true; # GTK settings (nwg-look, the shell's theming)
  programs.kdeconnect.enable = true; # also opens its firewall ports

  fonts.packages = with pkgs; [
    nerd-fonts.fira-code # terminal
    nerd-fonts.jetbrains-mono
    atkinson-hyperlegible # UI font
    noto-fonts
    noto-fonts-cjk-sans
    noto-fonts-color-emoji
  ];

  # ---------- Hardware ----------
  hardware.graphics.enable = true;
  hardware.bluetooth.enable = true;
  services.pipewire = { enable = true; alsa.enable = true; pulse.enable = true; };
  security.rtkit.enable = true;
  # Power: power-profiles-daemon is what the shell's power menu talks to; upower gives it battery info.
  services.power-profiles-daemon.enable = true;
  services.upower.enable = true;
  services.thermald.enable = true; # Intel CPU thermal management
  services.fwupd.enable = true; # ThinkPad firmware updates
  services.printing.enable = true;
  services.udisks2.enable = true;

  # ---------- Apps that need system integration ----------
  programs.zsh.enable = true;
  programs.steam.enable = true;
  programs.wireshark = { enable = true; package = pkgs.wireshark; };
  virtualisation.docker.enable = true;

  # ---------- User ----------
  users.users.jesus = {
    isNormalUser = true;
    description = "Jesus";
    shell = pkgs.zsh;
    extraGroups = [ "wheel" "networkmanager" "docker" "video" "audio" "wireshark" ];
  };

  environment.systemPackages = with pkgs; [
    xwayland-satellite # X11 apps (Steam, Java, ...) under niri
    sops age
    git vim wget curl rsync unzip zip p7zip unrar ntfs3g exfatprogs
    pciutils usbutils lsof file tree htop
  ];

  # Set at first install; never change it on upgrades.
  system.stateVersion = "26.11";
}
