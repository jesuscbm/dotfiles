#!/usr/bin/env bash
# Pull the live config from $HOME back into this repo.
set -euo pipefail
cd "$(dirname "$0")"
source ./manifest.sh

excludes=()
for e in "${RSYNC_EXCLUDES[@]}"; do excludes+=(--exclude="$e"); done

for f in "${DOTFILES[@]}"; do
    [[ -f "$HOME/$f" ]] && rsync -a "$HOME/$f" "./$f"
done

for d in "${CONFIG_DIRS[@]}"; do
    [[ -d "$HOME/.config/$d" ]] || { echo "skip: ~/.config/$d missing"; continue; }
    rsync -a --delete "${excludes[@]}" "$HOME/.config/$d/" "./$d/"
done

for pair in "${EXTRA_DIRS[@]}"; do
    repo="${pair%%:*}" target="${pair#*:}"
    [[ -d "$HOME/$target" ]] || continue
    rsync -a --delete "${excludes[@]}" "$HOME/$target/" "./$repo/"
done

git status --short
