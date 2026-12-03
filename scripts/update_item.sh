#!/bin/bash
set -euo pipefail

if [ $# -lt 2 ]; then
  echo "Usage: $0 <ITEM_NAME> <NEW_USERNAME>"
  exit 1
fi

BW_BIN="/Users/<USERNAME>/Downloads/bw"
ITEM_NAME="$1"
NEW_USER="$2"

echo "--- Updating item: $ITEM_NAME ---"

# 1. Generate a new 20-character password (no unlock required)
NEW_PASS=$("$BW_BIN" generate -uln --length 20)

# 2. Unlock vault
export BW_SESSION=$("$BW_BIN" unlock --raw)

# 3. Extract target UUID using POSIX tools (grep + sed + awk)
ITEM_UUID=$("$BW_BIN" get item "$ITEM_NAME" | /usr/bin/grep -o '"id":"[^"]*"' | /usr/bin/head -n 1 | /usr/bin/sed 's/"/ /g' | /usr/bin/awk '{print $3}')
echo "Target UUID: $ITEM_UUID"

# 4. Retrieve existing item JSON, safely initialize/update login object, encode, and edit
"$BW_BIN" get item "$ITEM_UUID" | \
/usr/bin/osascript -l JavaScript -e '
  function run(argv) {
    var item = JSON.parse(argv[0]);
    if (!item.login) item.login = {};
    item.login.username = argv[1];
    item.login.password = argv[2];
    return JSON.stringify(item);
  }
' "$(cat)" "$NEW_USER" "$NEW_PASS" | \
"$BW_BIN" encode | \
"$BW_BIN" edit item "$ITEM_UUID" > /dev/null

echo "Success! Item '$ITEM_NAME' updated with new password: $NEW_PASS"

# 5. Lock vault and clear session variable
"$BW_BIN" lock > /dev/null
unset BW_SESSION
echo "--- Vault locked & session cleared safely ---"
