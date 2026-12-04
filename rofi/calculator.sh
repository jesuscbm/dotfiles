#!/usr/bin/env bash

text=$((rofi -dmenu -p "Calculator" < /dev/null || exit 1) | bc -l )

if [ -z "$text" ]; then
    exit 1
fi
text=$(printf "%.4f\n" "$text")

notify-send "Calculator" "$text" -r 72364
