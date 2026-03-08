#!/usr/bin/env bash

if (( EUID == 0 )); then
    echo "Don't run this script as root."
    exit 1
fi

DOTFILES=( ".zshrc" ".lscolors" ".bashrc" ".clang-format" ".gitconfig" ".Xresources" ".gtkrc-2.0")
DOTDIRS=( "zotify" "nvim" "kitty" "bspwm" "picom" "polybar" "dunst" "cmus" "gsimplecal" "btop" "lf" "rofi" "gtk-2.0" "gtk-3.0" "gtk-4.0" "neofetch" "fastfetch" "cava" "rmpc" "mpd" )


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

# 3. Move dotfiles, with backup if necessary

echo "Moving dotfiles to $HOME and dotdirs to $HOME/.config"

if [ ! -d "$HOME/.config" ]; then
    mkdir --path "$HOME/.config"
fi

BACKUP_FOLDER="backup_$(date +%Y%m%d_%H%M%S)"
mkdir "$BACKUP_FOLDER"

for file in "${DOTFILES[@]}"; do
    if [[ -f "$HOME/$file" ]]; then
        mv "$HOME/$file" "$BACKUP_FOLDER/$file"
    fi
    if [[ ! -f "$file" ]]; then
        echo "File $file not found! Bad download?"
    else
        cp "$file" -t "$HOME"
    fi
done

for dir in "${DOTDIRS[@]}"; do
    if [[ -d "$HOME/.config/$dir" ]]; then
        mv "$HOME/.config/$dir" -t "$BACKUP_FOLDER"
    fi
    if [[ ! -d "$dir" ]]; then
        echo "Directory $dir not found! Bad download?"
    else
        cp -r "$dir" -t "$HOME/.config"
    fi
done

# 4. Final tweaks

echo "Putting some custom commands..."
cp -r ".custom_commands" -t "$HOME"

echo "Updating font cache..."
fc-cache -fv &> /dev/null

if [[ "$SHELL" != "/bin/zsh" ]]; then
    echo "Changing shell to zsh..."
    chsh -s /bin/zsh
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
