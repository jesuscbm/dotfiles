#!/usr/bin/env bash
chosen=$(printf "󰐥 Power Off\n Restart\n󰤄 Suspend\n Log out\n Lock" | rofi -dmenu -i -l 5 -p "")
case "$chosen" in 
	"󰐥 Power Off") shutdown now;;
	" Restart") reboot ;;
     "󰤄 Suspend") systemctl suspend ;;
    " Log out") pkill -15 bspwm;;
    " Lock") ~/.config/i3lock/lock.sh & ;;
	*) exit 1 ;;
esac
