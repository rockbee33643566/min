#!/usr/bin/env bash
set -euo pipefail

usage() {
    echo "Usage: $0 <nickname> [target_dir]" >&2
    echo "  nickname   3-16 chars: A-Z a-z 0-9 _" >&2
    echo "  target_dir directory containing accounts.json (default: script dir)" >&2
    exit 1
}

[ $# -ge 1 ] || usage
NICKNAME="$1"
TARGET_DIR="${2:-$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)}"

if [ ! -d "$TARGET_DIR" ]; then
    echo "Error: target directory not found: $TARGET_DIR" >&2
    exit 1
fi

if ! [[ "$NICKNAME" =~ ^[A-Za-z0-9_]{3,16}$ ]]; then
    echo "Error: invalid nickname '$NICKNAME' (expected 3-16 chars: A-Z a-z 0-9 _)" >&2
    exit 1
fi

python3 - "$NICKNAME" "$TARGET_DIR/accounts.json" <<'PY'
import hashlib
import json
import os
import secrets
import sys
import tempfile

nickname, path = sys.argv[1], sys.argv[2]

digest = bytearray(hashlib.md5(("OfflinePlayer:" + nickname).encode("utf-8")).digest())
digest[6] = (digest[6] & 0x0F) | 0x30
digest[8] = (digest[8] & 0x3F) | 0x80
profile_id = digest.hex()

account = {
    "active": True,
    "profile": {
        "capes": [],
        "id": profile_id,
        "name": nickname,
        "skin": {"id": "", "url": "", "variant": ""},
    },
    "type": "Offline",
    "ygg": {
        "extra": {
            "clientToken": secrets.token_hex(16),
            "userName": nickname,
        },
        "iat": 0,
        "token": "0",
    },
}

data = {"accounts": [account], "formatVersion": 3}

directory = os.path.dirname(os.path.abspath(path))
fd, tmp = tempfile.mkstemp(prefix=".accounts.", suffix=".json", dir=directory)
try:
    with os.fdopen(fd, "w", encoding="utf-8") as f:
        json.dump(data, f, indent=2, ensure_ascii=False)
        f.write("\n")
    os.chmod(tmp, 0o600)
    os.replace(tmp, path)
except BaseException:
    try:
        os.unlink(tmp)
    except OSError:
        pass
    raise

print(f"accounts.json updated: nickname={nickname}, uuid={profile_id}")
PY
