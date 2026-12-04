#!/usr/bin/env bash
# Lock screen: random wallpaper (blurred + dimmed) with the date, via i3lock.
# Bound to super+l (sxhkd) and "Lock" in ~/.config/rofi/powermenu.sh.

WALLDIR="$HOME/Downloads/.wallpaper"
CACHE="${XDG_CACHE_HOME:-$HOME/.cache}/i3lock"
FONT="$(fc-match -f '%{file}' 'FiraCode Nerd Font:style=SemiBold')"
FONT_LIGHT="$(fc-match -f '%{file}' 'FiraCode Nerd Font:style=Light')"

pgrep -x i3lock >/dev/null && exit 0   # already locked
mkdir -p "$CACHE"

res=$(xrandr --query | awk '/ connected primary/ {split($4,a,"+"); print a[1]; exit}')
[ -z "$res" ] && res=$(xrandr --query | awk '/ connected/ {for(i=3;i<=NF;i++) if ($i ~ /^[0-9]+x[0-9]+\+/) {split($i,a,"+"); print a[1]; exit}}')
[ -z "$res" ] && res=1920x1080

wall=$(find "$WALLDIR" -maxdepth 1 -type f \( -iname '*.png' -o -iname '*.jpg' -o -iname '*.jpeg' \) | shuf -n1)
img="$CACHE/lock.png"

if [ -n "$wall" ]; then
    # Blurred, dimmed background, cached per wallpaper + resolution.
    base="$CACHE/$(basename "${wall%.*}")-$res.png"
    if [ ! -f "$base" ] || [ "$wall" -nt "$base" ]; then
        magick "$wall" -resize "${res}^" -gravity center -extent "$res" \
            -scale 20% -blur 0x3 -resize "${res}!" -blur 0x4 \
            -fill '#0b0d14' -colorize 40% \
            \( -size "$res" radial-gradient:'#00000000'-'#000000b0' \) -compose over -composite \
            "$base"
    fi
    # Date on top (rendered at lock time). The i3lock ring sits in the centre.
    magick "$base" -gravity center \
        -font "$FONT"       -pointsize 64 -fill '#ffffffee' -annotate +0-300 "$(date '+%A')" \
        -font "$FONT_LIGHT" -pointsize 28 -fill '#ffffffbb' -annotate +0-230 "$(date '+%-d %B %Y')" \
        -font "$FONT_LIGHT" -pointsize 18 -fill '#ffffff88' -annotate +0+260 "type your password to unlock" \
        "$img"
    args=(-i "$img")
else
    args=(-c 0b0d14)
fi

# Pause notifications while locked so they don't show over the lock screen.
command -v dunstctl >/dev/null && dunstctl set-paused true
i3lock -n -e -f "${args[@]}"
command -v dunstctl >/dev/null && dunstctl set-paused false
