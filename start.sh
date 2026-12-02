#!/usr/bin/env bash

APP_DIR="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)"
cd "$APP_DIR"

pactl set-default-sink alsa_output.platform-es8389-sound.analog-stereo
pactl set-default-source mic-ns
pactl set-sink-volume @DEFAULT_SINK@ 50%

if [[ ! -x "$APP_DIR/venv/bin/python" ]]; then
    echo "Missing virtualenv at $APP_DIR/venv; run setup_service.sh first." >&2
    exit 1
fi

exec "$APP_DIR/venv/bin/python" "$APP_DIR/app.py"