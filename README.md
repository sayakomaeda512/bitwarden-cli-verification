# Bitwarden CLI Verification & Troubleshooting Guide (macOS)

## 📌 Overview / 検証の目的
To understand Bitwarden's zero-knowledge encryption architecture and basic secret retrieval workflows from a customer onboarding and technical support perspective, I conducted a hands-on verification using the **Bitwarden CLI (`bw`)** on macOS.

Bitwardenのゼロ知識暗号化アーキテクチャおよびCLIを用いたシークレット取得の基本フローを顧客導入・テクニカルサポートの視点から理解するため、macOS環境でBitwarden CLIの動作検証を行いました。

* **Environment**: macOS / Bitwarden CLI (`bw`) / Personal Free Account

---

## 🛠️ Verification Steps / 検証手順

### 1. Setup & Authentication (セットアップとログイン)
Granted execution permissions to the downloaded binary and authenticated via interactive login.
```bash
chmod +x ~/Downloads/bw
~/Downloads/bw login
```
* **Observation**: On initial execution, Bitwarden CLI automatically generates a local application data directory at `~/Library/Application Support/Bitwarden CLI` to store encrypted vault cache and configuration (`data.json`).

### 2. Vault Unlock & Session Management (保管庫のアンロックとセッション管理)
Set the temporary `BW_SESSION` key issued upon login/unlock into the current shell environment to decrypt vault items locally.
```bash
export BW_SESSION="<YOUR_SESSION_KEY>"
```
* **Re-issuing a Session Key**: If the session expires or a new terminal window is opened, a fresh key can be generated via:
```bash
export BW_SESSION=\$(~/Downloads/bw unlock --raw)
```

### 3. Retrieving Secrets & Searching Items (パスワード取得と検索)
Verified retrieving a specific password by item name and searching vault entries.
```bash
# Retrieve password for a specific item
~/Downloads/bw get password "TestApp"

# Search items by keyword
~/Downloads/bw list items --search "test"
```

### 4. Security Cleanup (セキュリティクリーンアップ)
Safely locked the vault, cleared environment variables, and terminated the session after testing.
```bash
~/Downloads/bw lock
unset BW_SESSION
~/Downloads/bw logout
```

---

## 💡 Key Technical Insights for Customer Support / サポート・導入視点の気づき

1. **Session Lifecycle Management (`login/logout` vs. `unlock/lock`)**
   * **`bw login` / `bw logout`**: Establishes or terminates the connection with the Bitwarden server and downloads/clears the local encrypted cache (requires full authentication & 2FA). Used for initial setup or decommissioning a device.
   * **`bw unlock` / `bw lock`**: Decrypts or locks the already-downloaded local vault using the master password, issuing a temporary random `BW_SESSION` key. Used for daily operations to balance security and convenience without repeating 2FA.
2. **Script & CI/CD Integration (`--raw` flag)**
   * By default, CLI commands output human-readable instructions. When passing outputs to environment variables or CI/CD pipelines, the `--raw` flag is essential to extract only the pure string value.
3. **Item Identification Best Practices (`name` vs. `id`)**
   * Querying by `name` can trigger a `More than one result was found` error if duplicate names exist. In production scripts or API workflows, targeting the unique UUID (`id`) ensures reliable execution.
4. **Local Cache Troubleshooting**
   * Knowing the default path (`~/Library/Application Support/Bitwarden CLI`) helps diagnose sync issues or reset corrupted local states (`data.json`), as well as configure custom paths via `BITWARDENCLI_APPDATA_DIR`.

---

## 🚀 Next Steps / 今後の検証予定
* Non-interactive authentication using Organization API Keys (`BW_CLIENTID` & `BW_CLIENTSECRET`) for CI/CD use cases.
* Bulk item creation and folder assignment using JSON templates and `bw encode`.
