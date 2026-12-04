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
  configDirs = [ "niri" "dms" "kitty" "nvim" "btop" "fastfetch" "rmpc" "zathura" ];
  # ~/dotfiles/<file> -> ~/<file>
  homeFiles = [ ".zshrc" ".lscolors" ".tmux.conf" ".clang-format" ];

  # Shell-generated purple colours + the same 2px corners as the shell and niri. Switches and
  # radio buttons keep their round shapes on purpose.
  gtkCss = ''
    @import url("dank-colors.css");
    window, decoration, decoration-overlay, headerbar, menu, .menu, menubar, popover > contents,
    popover > arrow, tooltip, button, entry, spinbutton, combobox, dropdown, notebook, frame,
    list, .card, .view, scrollbar slider, progressbar trough, progressbar progress, scale trough {
      border-radius: 2px;
    }
  '';
in
{
  home.username = "jesus";
  home.homeDirectory = "/home/jesus";
  home.stateVersion = "26.11"; # set at first install; never change it

  xdg.configFile = lib.genAttrs configDirs (d: { source = link d; });
  home.file = lib.genAttrs homeFiles (f: { source = link f; }) // {
    ".custom_commands".source = link ".custom_commands";
    ".local/share/applications".source = link "applications";
    # LibreWolf theme. Profile restored from Arch (~/.librewolf) into the XDG location this build uses.
    ".config/librewolf/librewolf/t7i8srxj.default-default/chrome".source = link "librewolf/chrome";
    ".config/librewolf/librewolf/t7i8srxj.default-default/user.js".source = link "librewolf/user.js";
  };

  # One purple palette everywhere: ~/dotfiles/dms/theme.json. Dux Shell generates the colour
  # files for GTK (dank-colors.css), kitty and niri from it; adw-gtk3 picks them up via the
  # import below. The BreezeX cursor isn't in nixpkgs; it's restored into ~/.icons.
  gtk = {
    enable = true;
    theme = { name = "adw-gtk3-dark"; package = pkgs.adw-gtk3; };
    iconTheme = { name = "Flat-Remix-Violet-Dark"; package = pkgs.flat-remix-icon-theme; };
    cursorTheme = { name = "BreezeX-Black"; size = 20; }; # keep in sync with niri/config.kdl
    font = { name = "Atkinson Hyperlegible"; size = 12; };
    gtk3.extraCss = gtkCss;
    gtk4.extraCss = gtkCss;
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
  services.mpd-mpris.enable = true; # exposes mpd over MPRIS: the bar's media widget, playerctl
  services.syncthing.enable = true;

  home.packages = with pkgs; [
    # desktop (niri and Dux Shell come from the system config)
    kitty libnotify wl-clipboard
    imv zathura pavucontrol playerctl brightnessctl
    sgt-puzzles # .custom_commands/menu-puzzles

    # shell & CLI
    neovim tree-sitter ripgrep fd fzf eza bat zoxide jq tealdeer ncdu tmux trash-cli
    vivid fastfetch btop nix-output-monitor
    yt-dlp ffmpeg mpv rmpc mpc pandoc typst mdcat hyperfine rclone

    # dev
    gcc gdb valgrind cmake gnumake ninja pkg-config ccache clang-tools universal-ctags cscope
    rustup nodejs yarn pnpm python3 uv jdk maven checkstyle google-java-format
    antigravity-cli # agy: theme + status line in ~/.gemini/antigravity-cli/settings.json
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
