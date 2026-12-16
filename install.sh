#!/usr/bin/env bash
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
LAN_DIR="${FREESM_LAUNCHER_DIR:-$HOME/.local/share/FreesmLauncher}"

usage() {
    echo "Usage: $0 <nickname> [target_dir]" >&2
    echo "  nickname   3-16 chars: A-Z a-z 0-9 _" >&2
    echo "  target_dir launcher data dir (default: $LAN_DIR)" >&2
    exit 1
}

[ $# -ge 1 ] || usage

NICKNAME="$1"
TARGET_DIR="${2:-$LAN_DIR}"

if [ ! -d "$SCRIPT_DIR/config" ]; then
    echo "Error: config directory not found: $SCRIPT_DIR/config" >&2
    exit 1
fi

if [ ! -x "$SCRIPT_DIR/set_account.sh" ]; then
    echo "Error: set_account.sh not executable: $SCRIPT_DIR/set_account.sh" >&2
    exit 1
fi

mkdir -p "$TARGET_DIR"
for item in "$SCRIPT_DIR"/config/*; do
    [ -e "$item" ] || continue
    [ "$(basename "$item")" = "accounts.json" ] && continue
    cp -r "$item" "$TARGET_DIR/"
done
"$SCRIPT_DIR/set_account.sh" "$NICKNAME" "$TARGET_DIR"
