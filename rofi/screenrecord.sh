#!/usr/bin/env bash

RECORD_PID_FILE="/tmp/screenrec.pid"
RESOLUTION="1920x1080"
FPS="30"
VIDEO_OUTPUT_DIR="$HOME/Videos"
IMAGE_OUTPUT_DIR="$HOME/Pictures/Screenshots"

start_recording() {
    local WITH_VOICE=$1
    mkdir -p "$VIDEO_OUTPUT_DIR"
    filename="$VIDEO_OUTPUT_DIR/recording_$(date +%y-%m-%d_%H:%M:%S)"
    sep=""
    i=""
    while [ -e "$filename$sep$i.mp4" ]; do
        sep="#"
        [ -n "$i" ] && i=$(( $i + 1 ))
        [ -z "$i" ] && i=1
    done
    filename="$filename$sep$i.mp4"

    if [[ "$WITH_VOICE" == "true" ]]; then
        ffmpeg -y -video_size "$RESOLUTION" -framerate "$FPS" -f x11grab -i :0.0 -f pulse -i default "$filename" > /dev/null 2>&1 &
    else
        ffmpeg -y -video_size "$RESOLUTION" -framerate "$FPS" -f x11grab -i :0.0 "$filename" > /dev/null 2>&1 &
    fi
    
    echo $! > "$RECORD_PID_FILE"
    notify-send "FFmpeg" "Screen recording started"
}

stop_recording() {
    if [[ -f "$RECORD_PID_FILE" ]]; then
        pid=$(cat "$RECORD_PID_FILE")
        kill "$pid" && rm "$RECORD_PID_FILE"
        notify-send "FFmpeg" "Screen recording stopped"
    else
        notify-send "FFmpeg" "No recording process found"
    fi
}

take_screenshot() {
    IMAGE_OUTPUT_DIR="$HOME/Pictures/Screenshots"

    filename="$IMAGE_OUTPUT_DIR/screenshot_$(date +%y-%m-%d_%H:%M:%S)"
    sep=""
    i=""
    while [ -e "$filename$sep$i.png" ]; do
        sep="#"
        [ -n "$i" ] && i=$(( i + 1 ))
        [ -z "$i" ] && i=1
    done
    filename="$filename$sep$i.png"

    sleep 0.1
    scrot "$@" "$filename" && xclip -selection clipboard -t image/png "$filename"
    notify-send -i "$filename" "Screenshot" "Screenshot saved to $filename and copied to clipboard" -r 923
}

pick_color () {
    COLOR=$(xcolor)

    echo "$COLOR" | xclip -selection clipboard -t text/plain
    notify-send "$COLOR" "<span background='$COLOR'>$COLOR</span> copied to clipboard" -r 923
}

menu="Fullscreen screenshot\nWindow screenshot\nRegion screenshot\nPick color\nStart recording\nStart recording (with voice)\nStop recording"

choice=$(echo -e "$menu" | rofi -dmenu -i -l 7 -p "Capture screen")

case "$choice" in
    "Fullscreen screenshot") take_screenshot ;;
    "Window screenshot") take_screenshot --focused ;;
    "Region screenshot") take_screenshot -s -f ;;
    "Start recording") start_recording "false" ;;
    "Start recording (with voice)") start_recording "true" ;;
    "Stop recording") stop_recording ;;
    "Pick color") pick_color ;;
    *) exit 0 ;;
esac
