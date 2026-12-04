# home-manager config for jesus.
#
# Configs are linked straight to the checkout at ~/dotfiles (mkOutOfStoreSymlink), so editing
# ~/.config/nvim/... edits the repo and takes effect immediately, no rebuild needed.
# This replaces install.sh, update_dotfiles.sh and manifest.sh once on NixOS.
{ config, pkgs, lib, ... }:
let
  repo = "${config.home.homeDirectory}/dotfiles";
  link = path: config.lib.file.mkOutOfStoreSymlink "${repo}/${path}";

  configDirs = [
    "niri" "rofi"
    "kitty" "nvim" "btop" "fastfetch" "neofetch"
    "rmpc" "mpd" "zotify" "zathura" "gsimplecal"
    "gtk-2.0" "gtk-3.0" "gtk-4.0"
  ];
  homeFiles = [ ".zshrc" ".bashrc" ".lscolors" ".clang-format" ".Xresources" ".gtkrc-2.0" ".tmux.conf" ];
in
{
  home.username = "jesus";
  home.homeDirectory = "/home/jesus";
  home.stateVersion = "26.11";

  xdg.configFile = lib.genAttrs configDirs (d: { source = link d; });
  home.file = lib.genAttrs homeFiles (f: { source = link f; }) // {
    ".custom_commands".source = link ".custom_commands";
    ".local/share/applications".source = link "applications";
  };

  home.sessionPath = [ "$HOME/.custom_commands" "$HOME/.local/bin" ];
  home.sessionVariables = {
    EDITOR = "nvim";
    TERMINAL = "kitty";
    BROWSER = "librewolf";
    MANPAGER = "nvim +Man!";
  };

  home.packages = with pkgs; [
    # --- desktop (niri + Dux Shell come from the system config) ---
    rofi rofi-emoji libnotify wl-clipboard nsxiv imagemagick
    gsimplecal nwg-look pavucontrol playerctl brightnessctl networkmanagerapplet
    kitty ghostty zathura vivid fastfetch btop

    # --- shell & CLI ---
    neovim tree-sitter ripgrep fd fzf eza bat zoxide jq tealdeer ncdu tmux trash-cli nix-output-monitor
    yt-dlp ffmpeg mpv rmpc mpd mpc pandoc hyperfine rclone wget
    typst mdcat # were vendored binaries in ~/.custom_commands

    # --- dev ---
    gcc gdb valgrind cmake gnumake ninja pkg-config ccache clang-tools universal-ctags cscope
    rustup nodejs yarn pnpm python3 uv pipx jdk maven gh git-lfs lazygit
    checkstyle google-java-format # were vendored binaries in ~/.custom_commands
    radare2 cutter hugo ollama google-cloud-sdk awscli2 docker-compose

    # --- security / networking ---
    nmap wireshark mtr traceroute whois dig socat netcat-openbsd hping arp-scan gobuster
    aircrack-ng macchanger wireguard-tools openconnect sshfs autossh

    # --- apps ---
    librewolf chromium thunderbird telegram-desktop discord slack spotify signal-desktop
    keepassxc bitwarden-desktop calibre anki gimp shotcut openshot-qt musescore
    libreoffice pdfarranger obs-studio prismlauncher syncthing localsend scrcpy
    tor-browser veracrypt transmission_4 qemu zapzap halloy aerc wikiman  # zotify was removed from nixpkgs: `uv tool install zotify`
    sgt-puzzles # used by rofi/puzzles.sh (the Arch package was 'puzzles')
  ];

  services.syncthing.enable = true;
  services.mpd = {
    enable = false; # the repo's mpd/mpd.conf is linked instead; flip this if you prefer HM to own it
  };

  programs.home-manager.enable = true;
}
