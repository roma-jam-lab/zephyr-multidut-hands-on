#!/usr/bin/env bash
# SPDX-License-Identifier: Apache-2.0

if [[ "${BASH_SOURCE[0]}" == "$0" ]]; then
    echo "Use: source ${BASH_SOURCE[0]}" >&2
    exit 1
fi

PROJECT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
ZEPHYR_DIR="$PROJECT_DIR/zephyr"
VENV_DIR="$PROJECT_DIR/.venv"

if [[ ! -f "$VENV_DIR/bin/activate" || ! -f "$ZEPHYR_DIR/zephyr-env.sh" ]]; then
    echo "Workspace is not initialized. Run scripts/setup.sh first." >&2
    return 1
fi

export VIRTUAL_ENV_DISABLE_PROMPT=1

source "$VENV_DIR/bin/activate" || return 1
source "$ZEPHYR_DIR/zephyr-env.sh" || return 1

echo "Zephyr environment activated."
echo "ZEPHYR_BASE=$ZEPHYR_BASE"
echo "west=$(command -v west)"