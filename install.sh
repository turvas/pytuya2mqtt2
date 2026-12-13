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

SYNC_ARGS=()

# 32-bit Raspberry Pi (armv6l/armv7l): PyPI has no prebuilt wheels for these, and building cffi and
# cryptography from source needs a C and Rust toolchain. Use the piwheels index instead and only
# accept prebuilt wheels. pyproject.toml caps cryptography below 43 on these platforms, because
# newer versions have no piwheels wheel.
case "$(uname -m)" in
	armv6l|armv7l)
		echo "32-bit ARM detected, using piwheels prebuilt packages"
		export UV_EXTRA_INDEX_URL="https://www.piwheels.org/simple"
		export UV_INDEX_STRATEGY="unsafe-best-match"
		export UV_NO_BUILD=1
		# re-resolve, a lock file from an earlier failed install may pin versions that have no wheel here
		SYNC_ARGS+=(--upgrade)
		;;
esac

# creates .venv (downloading the required Python if needed) and installs the dependencies from pyproject.toml
"$UV" sync "${SYNC_ARGS[@]}"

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
