#!/usr/bin/env bash

if (( EUID == 0 )); then
    echo "Don't run this script as root."
    exit 1
fi

set -uo pipefail
cd "$(dirname "$0")"
source ./manifest.sh
DOTFILES_DIR="$PWD"


# 1. Install Yay
if ! command -v yay &> /dev/null; then
    echo "Installing yay..."
    sudo pacman -S --needed --noconfirm git base-devel
    git clone https://aur.archlinux.org/yay-bin.git /tmp/yay-bin
    cd /tmp/yay-bin || exit
    makepkg -si --noconfirm
    cd - || exit
    rm -rf /tmp/yay-bin
else
    echo "Yay is already installed."
fi

# 2. Install Packages from list
if [ -f "packages.txt" ]; then
    echo "Installing packages from packages.txt..."
    grep -vE '^\s*$' packages.txt | yay -S --needed --noconfirm -
else
    echo "Skipping package installation."
fi

# 3. Copy dotfiles into place, backing up anything they replace

BACKUP_FOLDER="$HOME/.dotfiles_backup/$(date +%Y%m%d_%H%M%S)"
mkdir -p "$HOME/.config" "$BACKUP_FOLDER"
echo "Installing dotfiles (backups go to $BACKUP_FOLDER)"

place() { # place <source in repo> <target path>
    local src="$1" dst="$2"
    if [[ ! -e "$src" ]]; then
        echo "Missing $src in the repo, skipping"
        return
    fi
    if [[ -e "$dst" ]]; then
        mkdir -p "$BACKUP_FOLDER/$(dirname "${dst#"$HOME"/}")"
        mv "$dst" "$BACKUP_FOLDER/${dst#"$HOME"/}"
    fi
    mkdir -p "$(dirname "$dst")"
    cp -r "$src" "$dst"
}

for f in "${DOTFILES[@]}";    do place "$DOTFILES_DIR/$f" "$HOME/$f"; done
for d in "${CONFIG_DIRS[@]}"; do place "$DOTFILES_DIR/$d" "$HOME/.config/$d"; done
for pair in "${EXTRA_DIRS[@]}"; do
    place "$DOTFILES_DIR/${pair%%:*}" "$HOME/${pair#*:}"
done

# 4. Final tweaks

echo "Updating font cache..."
fc-cache -fv &> /dev/null

if [[ "$(basename "$SHELL")" != "zsh" ]]; then
    echo "Changing shell to zsh..."
    chsh -s "$(command -v zsh)"
fi

echo "Configuring LightDM..."

# Create the configuration directory if it doesn't exist
sudo mkdir -p /etc/lightdm/lightdm.conf.d

# Write the config strictly to a new file.
# This forces the settings regardless of what's in lightdm.conf
echo "[Seat:*]
greeter-session=lightdm-mini-greeter
user-session=bspwm" | sudo tee /etc/lightdm/lightdm.conf.d/50-custom.conf > /dev/null

GREETER_CONF="/etc/lightdm/lightdm-mini-greeter.conf"

if [ -f "$GREETER_CONF" ]; then
    sudo sed -i "s/^\s*user\s*=.*/user = $USER/" "$GREETER_CONF"
else
    echo "$GREETER_CONF not found. Skipping user setup."
fi

echo "Enabling LightDM..."
sudo systemctl enable lightdm.service


echo "Completed! Reboot your system"
