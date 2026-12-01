#!/bin/bash
pactl set-default-sink alsa_output.platform-es8389-sound.analog-stereo
pactl set-default-source mic-ns
pactl set-sink-volume @DEFAULT_SINK@ 50%
python app.py