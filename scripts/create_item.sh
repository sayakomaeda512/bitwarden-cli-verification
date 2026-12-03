#!/bin/bash
set -euo pipefail

if [ $# -lt 2 ]; then
  echo "Usage: $0 <ITEM_NAME> <USERNAME>"
  exit 1
fi

BW_BIN="/Users/<USERNAME>/Downloads/bw"
ITEM_NAME="$1"
ITEM_USER="$2"

echo "--- Creating new item: $ITEM_NAME ($ITEM_USER) ---"

# 1. Auto-generate a 20-character password (no session required)
NEW_PASS=$("$BW_BIN" generate -uln --length 20)

# 2. Unlock vault
export BW_SESSION=$("$BW_BIN" unlock --raw)

# 3. Populate JSON template via native osascript, Base64-encode, and create item
"$BW_BIN" get template item | \
/usr/bin/osascript -l JavaScript -e '
  function run(argv) {
    var item = JSON.parse(argv[0]);
    item.name = argv[1];
    item.login = {
      username: argv[2],
      password: argv[3]
    };
    return JSON.stringify(item);
  }
' "$(cat)" "$ITEM_NAME" "$ITEM_USER" "$NEW_PASS" | \
"$BW_BIN" encode | \
"$BW_BIN" create item > /dev/null

echo "Success! Item '$ITEM_NAME' created with auto-generated password: $NEW_PASS"
