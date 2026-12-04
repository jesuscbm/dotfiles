# System configuration for the ThinkPad T15 Gen 1 (i5-10210U, Intel UHD, Intel CNVi WiFi).
# Mirrors what the Arch install had enabled; see the migration kit's inventory/ for the source data.
{ pkgs, ... }:
{
  imports = [ ./hardware-configuration.nix ];

  # ---------- Boot ----------
  # GRUB, not systemd-boot: the shared ESP is only ~96 MB and systemd-boot copies every
  # kernel generation into it. GRUB reads kernels from /boot on the root partition.
  boot.loader = {
    efi = { canTouchEfiVariables = true; efiSysMountPoint = "/boot/efi"; };
    grub = {
      enable = true;
      efiSupport = true;
      device = "nodev";
      useOSProber = true; # Windows lives on nvme0n1p3/p4
      configurationLimit = 15;
    };
  };
  boot.kernelPackages = pkgs.linuxPackages_latest;
  # Windows keeps the hardware clock in local time.
  time.hardwareClockInLocalTime = true;

  # ---------- Basics ----------
  networking.hostName = "t15";
  networking.networkmanager.enable = true;
  networking.firewall.enable = true; # replaces ufw
  time.timeZone = "Europe/Madrid";
  i18n.defaultLocale = "en_US.UTF-8";
  console.keyMap = "es";

  nix.settings = {
    experimental-features = [ "nix-command" "flakes" ];
    auto-optimise-store = true;
    trusted-users = [ "root" "jesus" ];
  };
  # nh: `nh os switch` / `nh os test` with nix-output-monitor progress and a diff of what changed.
  programs.nh = {
    enable = true;
    flake = "/home/jesus/dotfiles";
    clean = { enable = true; dates = "weekly"; extraArgs = "--keep 10 --keep-since 14d"; };
  };
  # Per-project dev environments: put `use flake` in a project's .envrc (replaces pyenv/nvm).
  programs.direnv = { enable = true; nix-direnv.enable = true; };
  nixpkgs.config.allowUnfree = true;

  # Lets prebuilt binaries (Mason LSPs, pip wheels, random downloads) find a dynamic loader.
  programs.nix-ld.enable = true;

  # ---------- Desktop: niri + Dux Shell (formerly DankMaterialShell) ----------
  # niri config lives in ~/dotfiles/niri/config.kdl (linked by home-manager).
  programs.niri.enable = true;
  programs.dux-shell.enable = true; # bar, launcher, notifications, lock, power menu, OSDs
  services.displayManager.dux-greeter = {
    enable = true;
    compositor.name = "niri";
    configHome = "/home/jesus"; # greeter reuses the shell's wallpaper and theme
  };
  environment.sessionVariables.NIXOS_OZONE_WL = "1"; # Electron/Chromium apps run natively on Wayland
  services.xserver.xkb = { layout = "es"; model = "pc105"; };
  services.libinput.enable = true;

  programs.kdeconnect.enable = true; # also opens its firewall ports

  # ---------- Hardware & services ----------
  hardware.graphics.enable = true;
  hardware.bluetooth.enable = true;
  services.blueman.enable = true;
  services.pipewire = { enable = true; alsa.enable = true; pulse.enable = true; };
  security.rtkit.enable = true;
  services.tlp.enable = true;
  services.power-profiles-daemon.enable = false; # conflicts with tlp
  services.printing.enable = true;
  services.fwupd.enable = true;
  services.resolved.enable = true;
  services.tailscale.enable = true;
  services.nextdns.enable = true; # copy the arguments from the old /etc/conf.d/nextdns or nextdns.conf
  services.gnome.gnome-keyring.enable = true;
  services.gvfs.enable = true; # trash, MTP, network mounts in Thunar
  services.tumbler.enable = true; # thumbnails
  services.udisks2.enable = true;

  programs.thunar = {
    enable = true;
    plugins = with pkgs; [ thunar-archive-plugin thunar-media-tags-plugin thunar-volman thunar-vcs-plugin ];
  };
  programs.zsh.enable = true;
  programs.steam.enable = true;
  programs.wireshark = { enable = true; package = pkgs.wireshark; };
  programs.virt-manager.enable = true;
  programs.dconf.enable = true;

  virtualisation.docker.enable = true;
  virtualisation.libvirtd.enable = true;

  # ---------- Secrets (sops-nix) ----------
  # Encrypted secrets live in ~/dotfiles/secrets/*.yaml, so the repo can stay public.
  # The age key is derived from the machine's SSH host key; setup steps are in CLAUDE.md.
  # Example, once secrets/t15.yaml exists:
  #   sops.defaultSopsFile = ../../../secrets/t15.yaml;
  #   sops.secrets.nextdns-id = { };   # -> /run/secrets/nextdns-id
  sops.age.sshKeyPaths = [ "/etc/ssh/ssh_host_ed25519_key" ];
  services.openssh = { enable = true; openFirewall = false; }; # generates the host key sops uses

  # ---------- Users ----------
  users.users.jesus = {
    isNormalUser = true;
    description = "Jesus";
    shell = pkgs.zsh;
    extraGroups = [ "wheel" "networkmanager" "docker" "libvirtd" "video" "audio" "storage" "wireshark" ];
  };

  # ---------- Fonts ----------
  fonts.packages = with pkgs; [
    nerd-fonts.fira-code
    nerd-fonts.jetbrains-mono
    nerd-fonts.meslo-lg
    nerd-fonts.noto
    noto-fonts
    noto-fonts-cjk-sans
    noto-fonts-color-emoji
    font-awesome_5
    material-design-icons
    atkinson-hyperlegible
    libertine
    fira
    nunito
    quicksand
  ];

  # Minimal system-wide tools; everything else is per-user in nix/home.
  environment.systemPackages = with pkgs; [
    xwayland-satellite # X11 apps (Steam, Java, ...) under niri
    sops age ssh-to-age
    git vim wget curl rsync unzip zip p7zip unrar ntfs3g exfatprogs
    pciutils usbutils lsof file tree htop
  ];

  # Set at first install; do not change on upgrades.
  system.stateVersion = "26.11";
}
