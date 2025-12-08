#!/usr/bin/env bash

FOLDER="$HOME/Documents/Notes/"
options=$(printf "Delete note\n%s" "$(ls -t "$FOLDER" | grep "md$")")

choice=$(<<< "$options" rofi -dmenu -l 6 -p "Notes" )

if [ -z "$choice" ]; then
    exit 1
fi

if [[ "$choice" == "Delete note" ]]; then
    choice=$(<<< "$(ls -t "$FOLDER" | grep "md$")" rofi -dmenu -l 6 -p "Delete note" )
    if [ -z "$choice" ]; then
	exit 1
    fi
    rm "$FOLDER""$choice"
    exit 0
fi

if [[ "$choice" != *.md ]]; then
    choice="$choice.md"
fi

kitty -e nvim "$FOLDER""$choice"
