#!/usr/bin/env bash
# Run pytuya2mqtt with uv. Extra arguments are passed to main.py (e.g. ./run.sh -v)
set -euo pipefail

# systemd may not set HOME for a service that runs as root, so fall back to the account's home directory
HOME="${HOME:-$(getent passwd "$(id -u)" | cut -d: -f6)}"
UV="$HOME/.local/bin/uv"
cd "$(dirname "$(readlink -f "$0")")"

# keep everything uv creates inside the project directory (nothing under ~/.local or ~/.cache)
# must match install.sh
unset VIRTUAL_ENV
export UV_PROJECT_ENVIRONMENT="$PWD/.venv"
export UV_PYTHON_INSTALL_DIR="$PWD/.python"
export UV_CACHE_DIR="$PWD/.uv-cache"

# exec so signals (SIGTERM from systemd, Ctrl+C) reach the Python process directly
#
# --no-sync: never resolve or install packages at start-up, that is install.sh's job
# (re-run ./install.sh after updating the code)
exec "$UV" run --no-sync main.py "$@"
