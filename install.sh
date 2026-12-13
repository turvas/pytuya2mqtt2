#!/usr/bin/env bash
# Install pytuya2mqtt requirements with uv into the project's .venv
set -euo pipefail

UV="$HOME/.local/bin/uv"
cd "$(dirname "$(readlink -f "$0")")"

if [ ! -x "$UV" ]; then
	echo "uv not found at $UV" >&2
	echo "Install it with: curl -LsSf https://astral.sh/uv/install.sh | sh" >&2
	exit 1
fi

# keep everything uv creates inside the project directory (nothing under ~/.local or ~/.cache)
# must match run.sh
unset VIRTUAL_ENV
export UV_PROJECT_ENVIRONMENT="$PWD/.venv"
export UV_PYTHON_INSTALL_DIR="$PWD/.python"
export UV_CACHE_DIR="$PWD/.uv-cache"

# creates .venv (downloading the required Python if needed) and installs the dependencies from pyproject.toml
"$UV" sync

chmod +x run.sh install.sh
echo "Requirements installed. Run manually with ./run.sh"

# Install the systemd unit as-is to /etc/systemd/system
SERVICE_NAME="pytuya2mqtt.service"
UNIT_DEST="/etc/systemd/system/$SERVICE_NAME"

SUDO=""
if [ "$(id -u)" -ne 0 ]; then
	SUDO="sudo"
fi

$SUDO install -m 644 "$SERVICE_NAME" "$UNIT_DEST"
$SUDO systemctl daemon-reload

echo "Unit file installed to: $UNIT_DEST"
echo "Enable and start it with:"
echo "  sudo systemctl enable --now pytuya2mqtt"
echo "View logs with:"
echo "  journalctl -u pytuya2mqtt -f"
