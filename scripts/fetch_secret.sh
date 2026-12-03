!/bin/bash
set -euo pipefail

# フルパスを指定
BW_BIN="/Users/<name>/Downloads/bw"
ITEM_NAME="TestApp"

echo "--- Starting secret retrieval for: $ITEM_NAME ---"

# 1. 保管庫をアンロックして一時セッションキーを取得
export BW_SESSION=$("$BW_BIN" unlock --raw)

# 2. grep + sed + awk で一意のUUIDを抽出
ITEM_UUID=$("$BW_BIN" get item "$ITEM_NAME" | /usr/bin/grep -o '"id":"[^"]*"' | /usr/bin/head -n 1 | /usr/bin/sed 's/"/ /g' | /usr/bin/awk '{print $3}')
echo "Target UUID: $ITEM_UUID"

# 3. UUIDを使ってパスワードを取得・表示
SECRET_PASS=$("$BW_BIN" get password "$ITEM_UUID")
echo "Retrieved Password: $SECRET_PASS"

# 4. セキュリティ確保のため、終わったら自動で保管庫をロック＆セッション破棄
"$BW_BIN" lock > /dev/null
unset BW_SESSION
echo "--- Vault locked & session cleared safely ---"


