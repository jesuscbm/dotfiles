#!/usr/bin/env bash

notify-send "Timer finished"

ffplay -autoexit -nodisp ~/.config/polybar/src/assets/boing.ogg &> /dev/null
