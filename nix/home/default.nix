# home-manager config for jesus.
#
# Hand-written configs stay as plain files in this repo and are linked into place with
# mkOutOfStoreSymlink, so editing ~/.config/nvim/... edits ~/dotfiles directly and applies
# immediately. Only packages, services and theming are declared here.
{ config, pkgs, lib, ... }:
let
  repo = "${config.home.homeDirectory}/dotfiles";
  link = path: config.lib.file.mkOutOfStoreSymlink "${repo}/${path}";

  # ~/dotfiles/<dir> -> ~/.config/<dir>
  configDirs = [ "niri" "kitty" "nvim" "rofi" "btop" "fastfetch" "rmpc" "zathura" ];
  # ~/dotfiles/<file> -> ~/<file>
  homeFiles = [ ".zshrc" ".lscolors" ".tmux.conf" ".clang-format" ];
in
{
  home.username = "jesus";
  home.homeDirectory = "/home/jesus";
  home.stateVersion = "26.11"; # set at first install; never change it

  xdg.configFile = lib.genAttrs configDirs (d: { source = link d; });
  home.file = lib.genAttrs homeFiles (f: { source = link f; }) // {
    ".custom_commands".source = link ".custom_commands";
    ".local/share/applications".source = link "applications";
  };

  # Tokyo Night everywhere. The BreezeX cursor isn't in nixpkgs; it's restored into ~/.icons.
  gtk = {
    enable = true;
    theme = { name = "Tokyonight-Dark"; package = pkgs.tokyonight-gtk-theme; };
    iconTheme = { name = "Flat-Remix-Blue-Dark"; package = pkgs.flat-remix-icon-theme; };
    cursorTheme = { name = "BreezeX-Black"; size = 24; };
    font = { name = "Atkinson Hyperlegible"; size = 12; };
  };

  services.mpd = {
    enable = true;
    musicDirectory = "${config.home.homeDirectory}/Music";
    extraConfig = ''
      auto_update "yes"
      audio_output {
        type "pipewire"
        name "PipeWire"
      }
    '';
  };
  services.syncthing.enable = true;

  home.packages = with pkgs; [
    # desktop (niri and Dux Shell come from the system config)
    kitty ghostty rofi papirus-icon-theme libnotify wl-clipboard
    imv zathura pavucontrol playerctl brightnessctl
    sgt-puzzles # rofi/puzzles.sh

    # shell & CLI
    neovim tree-sitter ripgrep fd fzf eza bat zoxide jq tealdeer ncdu tmux trash-cli
    vivid fastfetch btop nix-output-monitor
    yt-dlp ffmpeg mpv rmpc mpc pandoc typst mdcat hyperfine rclone

    # dev
    gcc gdb valgrind cmake gnumake ninja pkg-config ccache clang-tools universal-ctags cscope
    rustup nodejs yarn pnpm python3 uv pipx jdk maven checkstyle google-java-format
    gh git-lfs lazygit radare2 cutter hugo ollama google-cloud-sdk awscli2 docker-compose qemu

    # security & networking
    nmap wireshark mtr traceroute whois dig socat netcat-openbsd hping arp-scan gobuster
    aircrack-ng macchanger wireguard-tools openconnect sshfs autossh

    # apps
    librewolf chromium tor-browser thunderbird aerc halloy
    telegram-desktop signal-desktop zapzap discord slack spotify
    keepassxc bitwarden-desktop veracrypt localsend scrcpy transmission_4
    libreoffice calibre anki pdfarranger gimp shotcut openshot-qt obs-studio musescore wikiman
    prismlauncher love # love runs Balatro
  ];

  programs.home-manager.enable = true;
}
