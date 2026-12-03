# Bitwarden CLI Verification & Automation Guide (macOS)

## 📌 Overview / 検証の目的
To understand Bitwarden's zero-knowledge encryption architecture and secret retrieval workflows from a customer onboarding and technical support perspective, I conducted hands-on verification using the **Bitwarden CLI (`bw`)** on macOS. 

Additionally, I designed and tested a lightweight shell script to safely automate secret retrieval using only standard POSIX utilities (`grep`, `sed`, `awk`), simulating restricted customer environments where external JSON parsers (like `jq` or `python`) cannot be installed.

Bitwardenのゼロ知識暗号化アーキテクチャおよびCLIを用いたシークレット取得フローを顧客導入・テクニカルサポートの視点から理解するため、macOS環境でBitwarden CLIの動作検証を行いました。さらに、外部ツール（`jq` 等）を追加インストールできない制限環境を想定し、標準コマンド（`grep` / `sed` / `awk`）のみを用いた安全な自動取得スクリプトを設計・検証しました。

* **Environment**: macOS / Bitwarden CLI (`bw`) / POSIX Standard Utilities (`grep`, `sed`, `awk`)

---

## 🛠️ Step-by-Step Verification / 基本動作の検証手順

### 1. Setup & Initial Authentication (セットアップと初回ログイン)
Granted execution permissions to the downloaded binary and authenticated via interactive login.

```bash
chmod +x ~/Downloads/bw
~/Downloads/bw login
```

* **Observation**: On initial execution, Bitwarden CLI automatically creates a local application data directory at `~/Library/Application Support/Bitwarden CLI` to store encrypted vault cache and configuration (`data.json`).

### 2. Vault Unlock & Session Management (保管庫のアンロックとセッション管理)
Set the temporary `BW_SESSION` key issued upon login/unlock into the shell environment to decrypt vault items locally.

```bash
export BW_SESSION="<YOUR_SESSION_KEY>"

# Re-issuing a fresh session key cleanly using --raw
export BW_SESSION=$(~/Downloads/bw unlock --raw)
```

### 3. Secret Retrieval & UUID Identification (パスワード取得とUUID特定)
Verified retrieving secrets by item name and extracting unique UUIDs (`id`) without external dependencies.

```bash
# Retrieve password by item name
~/Downloads/bw get password "TestApp"

# Extract unique UUID using standard POSIX tools (grep + sed + awk)
~/Downloads/bw get item "TestApp" | grep -o '"id":"[^"]*"' | head -n 1 | sed 's/"/ /g' | awk '{print $3}'

# Retrieve password reliably using the extracted UUID
~/Downloads/bw get password "<ITEM_UUID>"
```

### 4. Security Cleanup (手動クリーンアップ)

```bash
~/Downloads/bw lock
unset BW_SESSION
~/Downloads/bw logout
```

---

## ⚙️ Automation Script Design / セキュアな自動取得スクリプトの設計・検証

To demonstrate practical customer implementation patterns, I created a shell script (`fetch_secret.sh`) incorporating strict error handling (`set -euo pipefail`), full binary paths for `cron`/CI/CD compatibility, and automatic vault locking upon completion.

顧客の自動化要件を想定し、エラー時の即時停止（`set -euo pipefail`）、`cron` やCI/CD実行を見据えたフルパス指定、および処理完了後の自動ロックを組み込んだシェルスクリプトを作成・検証しました。

```bash
#!/bin/bash
set -euo pipefail

# Define full paths to prevent PATH issues in automated environments (e.g., cron, CI/CD)
BW_BIN="/Users/<USERNAME>/Downloads/bw"
ITEM_NAME="TestApp"

echo "--- Starting secret retrieval for: $ITEM_NAME ---"

# 1. Unlock vault and capture raw session key
export BW_SESSION=$("$BW_BIN" unlock --raw)

# 2. Extract unique UUID using standard POSIX utilities (no jq/python required)
ITEM_UUID=$("$BW_BIN" get item "$ITEM_NAME" | /usr/bin/grep -o '"id":"[^"]*"' | /usr/bin/head -n 1 | /usr/bin/sed 's/"/ /g' | /usr/bin/awk '{print $3}')
echo "Target UUID: $ITEM_UUID"

# 3. Retrieve secret using the unique UUID
SECRET_PASS=$("$BW_BIN" get password "$ITEM_UUID")
echo "Retrieved Password: $SECRET_PASS"

# 4. Enforce zero-trust lifecycle: lock vault and clear session variable immediately
"$BW_BIN" lock > /dev/null
unset BW_SESSION
echo "--- Vault locked & session cleared safely ---"
```

---

## 💡 Key Technical Insights for Customer Support / サポート・導入視点の気づき

1. **Session Lifecycle Management (`login/logout` vs. `unlock/lock`)**
   * **`bw login` / `bw logout`**: Establishes or terminates the server connection and downloads/clears the local encrypted cache (requires full authentication & 2FA). Used for initial device setup or decommissioning.
   * **`bw unlock` / `bw lock`**: Decrypts or locks the local vault using the master password, issuing a temporary random `BW_SESSION` key. Used for daily workflows to balance security and usability without repeating 2FA.
2. **Script & CI/CD Integration (`--raw` & `--passwordenv`)**
   * The `--raw` flag suppresses human-readable instructions so pure values can be passed cleanly to variables.
   * While interactive runs prompt for a master password, headless CI/CD pipelines can utilize `--passwordenv` (paired with Organization API Keys) for non-interactive execution.
3. **Item Identification Best Practices (`name` vs. `id`)**
   * Querying by `name` risks `More than one result was found` errors when duplicate names exist. Extracting and targeting the immutable UUID (`id`) ensures reliable automation.
4. **Environment-Agnostic Parsing & Full Paths**
   * Using standard tools (`grep`, `sed`, `awk`) and explicit full paths avoids dependency issues and `command not found` errors in restricted customer Linux/macOS environments.
5. **Local Cache Troubleshooting**
   * Understanding the default cache path (`~/Library/Application Support/Bitwarden CLI`) helps diagnose sync issues, reset corrupted local states (`data.json`), or customize storage paths via `BITWARDENCLI_APPDATA_DIR`.

---

## 🚀 Next Steps / 今後の検証予定
* Non-interactive authentication using Organization API Keys (`BW_CLIENTID` & `BW_CLIENTSECRET`).
* Bulk item creation and folder assignment using JSON templates and `bw encode`.
