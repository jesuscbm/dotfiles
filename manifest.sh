# Shared list of what this repo manages. Sourced by install.sh and update_dotfiles.sh
# so the two can't drift apart.

# Files that live directly in $HOME
DOTFILES=( .zshrc .bashrc .lscolors .clang-format .Xresources .gtkrc-2.0 .tmux.conf )

# Directories that live in $HOME/.config
CONFIG_DIRS=(
    bspwm sxhkd polybar picom dunst rofi i3lock
    kitty nvim btop fastfetch neofetch
    rmpc mpd zotify zathura gsimplecal
    gtk-2.0 gtk-3.0 gtk-4.0
)

# Other directories: "repo_dir:target_path_relative_to_HOME"
EXTRA_DIRS=(
    ".custom_commands:.custom_commands"
    "applications:.local/share/applications"
)

# Never copied into the repo (machine state, caches, secrets)
RSYNC_EXCLUDES=(
    .git venv log credentials.json
    mpd.db mpdstate tag_cache
    mimeinfo.cache claude-code-url-handler.desktop
    '*.bak' a.out '*.session'
)
