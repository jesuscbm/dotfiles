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
  configDirs = [ "niri" "dms" "kitty" "nvim" "btop" "fastfetch" "zathura" ];
  # ~/dotfiles/<file> -> ~/<file>
  homeFiles = [ ".zshrc" ".bashrc" ".lscolors" ".tmux.conf" ".clang-format" ];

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

  # Qt counterpart of dank-colors.css, built from the same palette. Roles in QPalette order:
  # WindowText Button Light Midlight Dark Mid Text BrightText ButtonText Base Window Shadow
  # Highlight HighlightedText Link LinkVisited AlternateBase NoRole ToolTipBase ToolTipText
  # PlaceholderText.
  palette = builtins.fromJSON (builtins.readFile ../dms/theme.json);
  qtColors = with palette; let
    row = lib.concatStringsSep ", " [
      surfaceText surfaceContainerHigh surfaceContainerHighest surfaceVariant surfaceContainerLowest
      outlineVariant surfaceText "#ffffff" surfaceText surfaceContainerLow background "#000000"
      primary primaryText primary tertiary surfaceContainer background surfaceContainerHigh
      surfaceText surfaceVariantText
    ];
    dim = lib.concatStringsSep ", " [
      outline surfaceContainer surfaceContainerHigh surfaceVariant surfaceContainerLowest
      outlineVariant outline "#ffffff" outline surfaceContainerLow background "#000000"
      primaryContainer onPrimaryContainer secondary outline surfaceContainer background
      surfaceContainerHigh surfaceText outline
    ];
  in ''
    [ColorScheme]
    active_colors=${row}
    inactive_colors=${row}
    disabled_colors=${dim}
  '';
  qtctConf = ''
    [Appearance]
    style=Fusion
    custom_palette=true
    color_scheme_path=${config.xdg.configHome}/qt6ct/colors/purple.conf
    icon_theme=Flat-Remix-Violet-Dark
    standard_dialogs=gtk3

    [Fonts]
    general="Atkinson Hyperlegible,12,-1,5,400,0,0,0,0,0,0,0,0,0,0,1"
    fixed="FiraCode Nerd Font,11,-1,5,400,0,0,0,0,0,0,0,0,0,0,1"
  '';
in
{
  home.username = "jesus";
  home.homeDirectory = "/home/jesus";
  home.stateVersion = "26.11"; # set at first install; never change it

  home.file = lib.genAttrs homeFiles (f: { source = link f; }) // {
    ".custom_commands".source = link ".custom_commands";
    ".local/share/applications".source = link "applications";
    # LibreWolf theme. Profile restored from Arch (~/.librewolf) into the XDG location this build uses.
    ".config/librewolf/librewolf/t7i8srxj.default-default/chrome".source = link "librewolf/chrome";
    ".config/librewolf/librewolf/t7i8srxj.default-default/user.js".source = link "librewolf/user.js";
    # Telegram only reads .tdesktop-theme files; apply once from the app (see themes/telegram.nix).
    ".local/share/telegram-themes/purple.tdesktop-theme".source =
      pkgs.callPackage ./themes/telegram.nix { } palette;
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

  # Fusion's corners are already near-square; colours come from qtColors above.
  xdg.configFile = lib.genAttrs configDirs (d: { source = link d; }) // {
    "qt6ct/colors/purple.conf".text = qtColors;
    "qt6ct/qt6ct.conf".text = qtctConf;
    "qt5ct/qt5ct.conf".text = qtctConf;
    # rmpc: config and hook stay live-linked; the theme is generated from the palette.
    "rmpc/config.ron".source = link "rmpc/config.ron";
    "rmpc/notify".source = link "rmpc/notify";
    "Vencord/themes/square.css".source = ./themes/discord-square.css; # enabled in vencordThemes below
    "rmpc/themes/purple.ron".text = builtins.replaceStrings
      (map (k: "@${k}@") (builtins.attrNames palette))
      (builtins.attrValues palette)
      (builtins.readFile ../rmpc/theme.ron.in);
  };

  services.mpd = {
    enable = true;
    musicDirectory = "${config.home.homeDirectory}/Music";
    extraConfig = ''
      auto_update "yes"
      restore_paused "yes" # resume where you left off, but don't start playing on login
      audio_output {
        type "pipewire"
        name "PipeWire"
      }
    '';
  };
  # Weekly check for new QuantumLauncher/Metrolist releases (not covered by `nh os switch -u`).
  # Only notifies; updating stays manual: pkgs/update, then nh os switch.
  systemd.user.services.pkgs-update-check = {
    Unit.Description = "Check hand-packaged apps for new releases";
    Service = {
      Type = "oneshot";
      ExecStart = "${repo}/pkgs/update --check";
      Environment = "PATH=${lib.makeBinPath (with pkgs; [ bash coreutils curl jq gnugrep gnused libnotify ])}";
    };
  };
  systemd.user.timers.pkgs-update-check = {
    Unit.Description = "Weekly release check for hand-packaged apps";
    Timer = { OnCalendar = "weekly"; Persistent = true; RandomizedDelaySec = "1h"; }; # catches up after the laptop was off
    Install.WantedBy = [ "timers.target" ];
  };
  services.mpd-mpris.enable = true; # exposes mpd over MPRIS: the bar's media widget, playerctl
  services.syncthing.enable = true;

  home.packages = with pkgs; [
    # desktop (niri and Dux Shell come from the system config)
    kitty libnotify wl-clipboard
    glib # gdbus: the bar's screen recorder checks the ScreenCast portal with it
    imv zathura pavucontrol playerctl brightnessctl
    sgt-puzzles # .custom_commands/menu-puzzles

    # shell & CLI
    neovim tree-sitter ripgrep fd fzf eza zoxide jq ncdu tmux trash-cli libqalculate
    vivid fastfetch btop nix-output-monitor
    yt-dlp ffmpeg mpv rmpc mpc pandoc typst mdcat hyperfine rclone

    # dev
    gcc gdb valgrind cmake gnumake ninja pkg-config ccache clang-tools universal-ctags cscope
    rustup nodejs yarn pnpm python3 uv jdk maven checkstyle google-java-format
    antigravity-cli # agy: theme + status line in ~/.gemini/antigravity-cli/settings.json
    gh git-lfs lazygit radare2 cutter hugo ollama google-cloud-sdk awscli2 docker-compose qemu perf

    # security & networking
    nmap wireshark mtr traceroute whois dig socat netcat-openbsd hping arp-scan gobuster
    aircrack-ng macchanger wireguard-tools openconnect sshfs autossh

    # apps
    librewolf chromium tor-browser thunderbird aerc halloy
    telegram-desktop signal-desktop zapzap slack spotify
    (discord.override { withVencord = true; }) # Vencord loads the palette themes below
    keepassxc bitwarden-desktop veracrypt localsend scrcpy transmission_4
    libreoffice calibre anki pdfarranger gimp shotcut openshot-qt musescore wikiman
    prismlauncher love # love runs Balatro
    irssi kcc
    # not in nixpkgs, packaged in ../pkgs (bump with pkgs/update). QuantumLauncher keeps its
    # instances, accounts and own Java runtimes in ~/.local/share/QuantumLauncher; the JREs run via nix-ld.
    (callPackage ../pkgs/quantumlauncher.nix { })
    (callPackage ../pkgs/metrolist.nix { })
  ];

  # ---------- Apps with their own theme formats, all from the same palette ----------
  # bat: generated .tmTheme (home-manager rebuilds bat's theme cache).
  programs.bat = {
    enable = true;
    config.theme = "purple";
    themes.purple.src = pkgs.writeText "purple.tmTheme" (import ./themes/bat.nix palette);
  };

  # Discord: Dux Shell already writes Vencord/themes/dank-discord.css (colours); square.css adds
  # the 2px corners. Vencord owns settings.json, so the two are switched on there by merging,
  # not by replacing the file. Restart Discord after a rebuild for it to notice.
  home.activation.vencordThemes = lib.hm.dag.entryAfter [ "writeBoundary" ] ''
    f=${config.xdg.configHome}/Vencord/settings/settings.json
    run mkdir -p "$(dirname "$f")"
    [ -s "$f" ] || echo '{}' > "$f"
    ${pkgs.jq}/bin/jq '.enabledThemes = ((.enabledThemes // []) + ["dank-discord.css", "square.css"] | unique)' "$f" > "$f.tmp" \
      && run mv "$f.tmp" "$f"
  '';

  # delta: git's pager, using the bat theme above. Lives in ~/.config/git/config; git reads it
  # alongside the hand-kept ~/.gitconfig. Added lines on the accent container, removed ones on
  # the error colour mixed into the background.
  programs.git.enable = true;
  programs.delta = {
    enable = true;
    enableGitIntegration = true;
    options = let
      ch = c: i: lib.fromHexString (builtins.substring i 2 c);
      hex2 = n: let h = lib.toLower (lib.toHexString n); in if n < 16 then "0" + h else h;
      mix = a: b: t: "#" + lib.concatMapStrings (i: hex2 (builtins.floor (ch a i * (1 - t) + ch b i * t))) [ 1 3 5 ];
    in with palette; {
      syntax-theme = "purple";
      navigate = true; # n / N jump between files
      line-numbers = true;
      line-numbers-zero-style = outline;
      line-numbers-minus-style = error;
      line-numbers-plus-style = primary;
      plus-style = "syntax ${primaryContainer}";
      plus-emph-style = "syntax ${mix primaryContainer primary 0.35}";
      minus-style = "syntax ${mix background error 0.18}";
      minus-emph-style = "syntax ${mix background error 0.35}";
      file-style = "${primary} bold";
      file-decoration-style = "${outlineVariant} ul";
      hunk-header-style = "line-number syntax";
      hunk-header-line-number-style = primary;
      hunk-header-decoration-style = "${outlineVariant} box";
    };
  };

  # tldr pages, refreshed in the background by a systemd user timer (enableAutoUpdates).
  programs.tealdeer.enable = true;

  programs.home-manager.enable = true;
}
