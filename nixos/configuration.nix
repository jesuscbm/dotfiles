# System configuration for the ThinkPad T15 Gen 1 (i5-10210U, Intel UHD, Intel CNVi WiFi).
# Desktop: niri + Dux Shell. User-level packages and dotfile links live in home/.
{ config, pkgs, ... }:
{
  imports = [ ./hardware-configuration.nix ];

  # ---------- Boot ----------
  # GRUB, not systemd-boot: the ESP shared with Windows is only ~96 MB, and systemd-boot copies
  # every kernel generation into it. GRUB reads kernels from /boot on the root partition.
  boot.loader = {
    # The BIOS has Boot Order Lock on (Startup menu, behind the supervisor password): every boot
    # it restores its saved entries and drops new ones. So don't write NVRAM; install GRUB into
    # \EFI\GRUB\, which the saved "GRUB" entry already points at.
    efi = { canTouchEfiVariables = false; efiSysMountPoint = "/boot/efi"; };
    grub = {
      enable = true;
      enableCryptodisk = true;
      efiSupport = true;
      mirroredBoots = [{
        path = "/boot";
        devices = [ "nodev" ];
        efiSysMountPoint = "/boot/efi";
        efiBootloaderId = "GRUB";
      }];
      useOSProber = true; # adds Windows to the menu
      theme = pkgs.callPackage ./grub/theme.nix { }; # synthwave + palette, see grub/theme.nix
      splashImage = null;
      gfxmodeEfi = "1920x1080";
      configurationLimit = 15;
    };
    # The menu only shows after the GRUB passphrase, so this is pure waiting. Any key stops it.
    timeout = 2;
  };
  boot.kernelPackages = pkgs.linuxPackages_latest;

  # Quiet boot: after GRUB, a palette splash with a spinner (plymouth/theme.nix) until niri
  # starts, instead of scrolling kernel text. i915 in the initrd so the splash shows right away.
  boot.plymouth = {
    enable = true;
    theme = "purple";
    themePackages = [ (pkgs.callPackage ./plymouth/theme.nix { }) ];
  };
  boot.initrd.kernelModules = [ "i915" ];
  boot.consoleLogLevel = 3;
  boot.kernelParams = [ "quiet" "udev.log_level=3" "rd.udev.log_level=3" "vt.global_cursor_default=0" ];
  # Text consoles (Ctrl+Alt+F2...) in the desktop palette instead of stock VGA colours.
  console.colors = let p = builtins.fromJSON (builtins.readFile ../dms/theme.json); in
    map (c: builtins.substring 1 6 c) (with p; [
      background error secondary warning primary tertiary info surfaceText
      outline error secondary warning primary onPrimaryContainer tertiary "#ffffff"
    ]);
  time.hardwareClockInLocalTime = true; # Windows keeps the RTC in local time

  # One passphrase per boot: GRUB asks for it to read /boot (inside the encrypted root), and the
  # initrd then unlocks the same disk with a key file instead of asking again. The key is only
  # embedded in the initrd, which itself lives on the encrypted disk, so it is never exposed.
  # Create it once (see README "Disk key file") before the first rebuild that uses this.
  boot.initrd.luks.devices."cryptroot" = {
    allowDiscards = true;
    keyFile = "/cryptroot.key";
  };
  boot.initrd.secrets."/cryptroot.key" = "/etc/secrets/initrd/cryptroot.key";
  swapDevices = [
    {
      device = "/dev/disk/by-partuuid/6594ba97-7614-445e-9dd7-e4aba3f98ec3";
      randomEncryption = {
        enable = true;
        allowDiscards = true;
      };
    }
  ];

  # ---------- Locale & network ----------
  networking.hostName = "t15";
  networking.networkmanager.enable = true;
  # Nothing here needs the network before the desktop; waiting for it cost ~5.6 s of boot.
  systemd.services.NetworkManager-wait-online.enable = false;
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
  # Encrypted secrets live in ~/dotfiles/secrets/, so the repo can stay public. Recipients are in
  # .sops.yaml: jesus's key (~/.config/sops/age/keys.txt, for `sops secrets/t15.yaml`) and the
  # machine key below, which decrypts them at boot into /run/secrets.
  sops.age = {
    keyFile = "/var/lib/sops-nix/key.txt";
    generateKey = true;
    sshKeyPaths = [ ];
  };
  sops.defaultSopsFile = ../secrets/t15.yaml;
  sops.secrets.git-smtp-pass = { };
  # Gmail app password for `git send-email`; ~/.gitconfig pulls this in with [include].
  sops.templates."git-sendemail.conf" = {
    owner = "jesus";
    content = ''
      [sendemail]
      	smtpPass = ${config.sops.placeholder.git-smtp-pass}
    '';
  };

  # ---------- Desktop ----------
  programs.niri.enable = true; # config: ~/dotfiles/niri/config.kdl
  programs.dux-shell.enable = true; # bar, launcher, notifications, lock, power menu, OSDs
  services.displayManager.dux-greeter = {
    enable = true;
    compositor.name = "niri";
    configHome = "/home/jesus"; # greeter reuses the shell's wallpaper and theme
  };
  # The disk passphrase already proved who you are: log straight in once per boot. After a
  # logout greetd falls back to the normal greeter. The lock screen still needs password or finger.
  services.greetd.settings.initial_session = { user = "jesus"; command = "${config.programs.niri.package}/bin/niri-session"; };
  environment.sessionVariables.NIXOS_OZONE_WL = "1"; # Electron/Chromium apps run natively on Wayland
  # Qt apps (KeePassXC, Telegram, OBS, Anki...) read their look from qt5ct/qt6ct, whose purple
  # palette home/default.nix generates from dms/theme.json.
  qt = { enable = true; platformTheme = "qt5ct"; };

  programs.thunar = {
    enable = true;
    plugins = with pkgs; [ thunar-archive-plugin thunar-media-tags-plugin thunar-volman ];
  };
  services.gvfs.enable = true; # trash, phones (MTP) and network shares in Thunar
  services.tumbler.enable = true; # thumbnails
  programs.gpu-screen-recorder.enable = true; # backend of the bar's Screen Recorder plugin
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
  # Fingerprint (Synaptics 06cb:00bd). Enroll with `fprintd-enroll`. Enabling fprintd turns on
  # fingerprint-or-password for every PAM service: sudo, polkit prompts, the lock screen.
  services.fprintd.enable = true;

  # After one successful sudo, it stays unlocked in every terminal until reboot (timestamps live
  # in /run). `sudo -K` locks it again by hand.
  security.sudo.extraConfig = ''
    Defaults timestamp_type=global
    Defaults timestamp_timeout=-1
  '';

  # ---------- Apps that need system integration ----------
  programs.zsh = {
    enable = true;
    # ~/.zshrc does its own cached compinit and prompt; the system-wide ones cost ~45 ms per shell.
    enableGlobalCompInit = false;
    promptInit = "";
  };
  # `, <cmd>` runs a program once without installing it (comma), `nix-locate bin/<cmd>` says
  # which package has it. Both read the prebuilt index from the nix-index-database input.
  # The shells' not-found hook is off: it ran nix-locate (~3 s) on every typo. The rcs print
  # a hint to use comma instead.
  programs.nix-index = { enable = true; enableZshIntegration = false; enableBashIntegration = false; };
  programs.nix-index-database.comma.enable = true;
  programs.steam.enable = true;
  programs.wireshark = { enable = true; package = pkgs.wireshark; };
  # Socket-activated: the daemon starts on the first `docker` command instead of at boot.
  virtualisation.docker = { enable = true; enableOnBoot = false; };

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
    claude-code
  ];

  # Set at first install; never change it on upgrades.
  system.stateVersion = "26.11";
}
