#!/usr/bin/env bash

SEP1=$'\x1d'  # Group separator between entries
SEP2=$'\x1e'  # Unit separator between timestamp and content
HISTFOLDER="$HOME/.cliphist"
NUMBER_OF_ENTRIES=10

files=$(ls -t "$HISTFOLDER" | head -n 10)

for 

# Get the most recent entries first (reverse the array)
for ((i=${#files[@]}-1, count=0; i>=0 && count<NUMBER_OF_ENTRIES; i--, count++)); do
    echo $i
    echo $files[$i]
done

