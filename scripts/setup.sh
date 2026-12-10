#!/usr/bin/env bash
# SPDX-License-Identifier: Apache-2.0

set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
REPO_DIR="$(dirname "$SCRIPT_DIR")"
WORKSPACE_DIR="$(dirname "$REPO_DIR")"
ZEPHYR_DIR="$WORKSPACE_DIR/zephyr"
VENV_DIR="$WORKSPACE_DIR/.venv"

echo "Repository: $REPO_DIR"
echo "Workspace:  $WORKSPACE_DIR"
echo "Zephyr:     $ZEPHYR_DIR"
echo "Python env: $VENV_DIR"

# Verify repository structure.
if [[ ! -f "$REPO_DIR/west.yml" ]]; then
    echo "Error: west.yml not found in $REPO_DIR" >&2
    exit 1
fi

cd "$WORKSPACE_DIR"

# Protect existing workspaces.
if [[ -d .west ]]; then
    manifest_path="$(git config --file .west/config --get manifest.path)"

    if [[ "$(realpath "$manifest_path")" != "$REPO_DIR" ]]; then
        echo "Error: another west workspace already exists." >&2
        exit 1
    fi
fi

# Create Python virtual environment.
if [[ ! -x "$VENV_DIR/bin/python" ]]; then
    python3 -m venv "$VENV_DIR"
fi

source "$VENV_DIR/bin/activate"

python -m pip install --upgrade pip west

# Initialize west workspace.
if [[ ! -d .west ]]; then
    west init -l "$REPO_DIR"
fi

west update

# Install Zephyr dependencies.
python -m pip install -r "$ZEPHYR_DIR/scripts/requirements.txt"

# ESP32 development dependencies.
python -m pip install esptool
west blobs fetch hal_espressif

west zephyr-export

# Copy activation script.
cp "$SCRIPT_DIR/activate.sh" \
   "$WORKSPACE_DIR/activate.sh"

echo
echo "Workspace ready. Activate it with:"
echo "  source \"$WORKSPACE_DIR/activate.sh\""