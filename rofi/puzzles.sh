#!/usr/bin/env bash

FOLDER="/usr/share/applications"
declare -A games
options=""

for deskfile in "$FOLDER"/puzzles-*; do
    name=$(grep -m 1 "^Name=" "$deskfile" | cut -d'=' -f2)
    icon=$(grep -m 1 "^Icon=" "$deskfile" | cut -d'=' -f2)
    exec_cmd=$(grep -m 1 "^Exec=" "$deskfile" | cut -d'=' -f2 | sed 's/ %[a-zA-Z]//g')

    if [[ -n "$name" ]]; then
        [[ -n "$options" ]] && options+=$'\n'
        options+="${name}\0icon\x1f${icon}"
        games["$name"]="$exec_cmd"
    fi
done

choice=$(echo -e "$options" | sort | rofi -dmenu -i -show-icons -l 10 -p "Puzzles")

if [[ -n "$choice" && -n "${games[$choice]}" ]]; then
    ${games[$choice]} >/dev/null 2>&1 &
fi
