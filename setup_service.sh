#!/usr/bin/env bash
set -euo pipefail

APP_DIR="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)"
APP_USER="${APP_USER:-m2}"
SERVICE_NAME="quectel-pi-ai-assistant"
SERVICE_TEMPLATE="$APP_DIR/$SERVICE_NAME.service"
SERVICE_PATH="/etc/systemd/system/$SERVICE_NAME.service"

if [[ "${EUID}" -ne 0 ]]; then
    echo "Run this setup as root (for example: sudo bash setup_service.sh)." >&2
    exit 1
fi

for command in systemctl loginctl runuser getent python3 sed; do
    if ! command -v "$command" >/dev/null 2>&1; then
        echo "Required command not found: $command" >&2
        exit 1
    fi
done

if ! id "$APP_USER" >/dev/null 2>&1; then
    echo "Service user does not exist: $APP_USER" >&2
    exit 1
fi

if [[ ! -f "$SERVICE_TEMPLATE" || ! -f "$APP_DIR/requirements.txt" ]]; then
    echo "Run this script from the project directory; required files are missing." >&2
    exit 1
fi

APP_HOME="$(getent passwd "$APP_USER" | cut -d: -f6)"
APP_UID="$(id -u "$APP_USER")"
APP_GROUP="$(id -gn "$APP_USER")"
CONFIG_DIR="$APP_HOME/.config/$SERVICE_NAME"
ENV_FILE="$CONFIG_DIR/service.env"

if ! runuser -u "$APP_USER" -- test -w "$APP_DIR"; then
    echo "$APP_USER must own or be able to write to $APP_DIR." >&2
    exit 1
fi

if [[ ! -x "$APP_DIR/venv/bin/python" ]]; then
    runuser -u "$APP_USER" -- python3 -m venv "$APP_DIR/venv"
fi
runuser -u "$APP_USER" -- "$APP_DIR/venv/bin/python" -m pip install -r "$APP_DIR/requirements.txt"

install -d -o "$APP_USER" -g "$APP_GROUP" -m 700 "$CONFIG_DIR"
if [[ ! -s "$ENV_FILE" ]] || ! grep -q '^GEMINI_API_KEY=.' "$ENV_FILE"; then
    api_key="${GEMINI_API_KEY:-}"
    if [[ -z "$api_key" ]]; then
        read -r -s -p "Gemini API key (saved to $ENV_FILE): " api_key
        printf '\n'
    fi
    if [[ ! "$api_key" =~ ^[A-Za-z0-9_.-]+$ ]]; then
        echo "The Gemini API key is empty or contains unsupported characters." >&2
        exit 1
    fi
    printf 'GEMINI_API_KEY=%s\n' "$api_key" > "$ENV_FILE"
    unset api_key
fi
chown "$APP_USER:$APP_GROUP" "$ENV_FILE"
chmod 600 "$ENV_FILE"

sed \
    -e "s|@APP_USER@|$APP_USER|g" \
    -e "s|@APP_DIR@|$APP_DIR|g" \
    -e "s|@APP_UID@|$APP_UID|g" \
    -e "s|@ENV_FILE@|$ENV_FILE|g" \
    "$SERVICE_TEMPLATE" > "$SERVICE_PATH"
chmod 644 "$SERVICE_PATH"

loginctl enable-linger "$APP_USER"
systemctl daemon-reload
systemctl enable --now "$SERVICE_NAME.service"

echo "Installed and started $SERVICE_NAME.service."
echo "Check logs with: journalctl -u $SERVICE_NAME.service -f"
echo "To update the Gemini API key later, edit $ENV_FILE and run:"
echo "  systemctl restart $SERVICE_NAME.service"
