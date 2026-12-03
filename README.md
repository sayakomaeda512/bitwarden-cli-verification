# Bitwarden CLI Verification & Automation Guide (macOS)

## 📌 Overview / 検証の目的
To understand Bitwarden's zero-knowledge encryption architecture and secret lifecycle workflows (CRUD) from a customer onboarding and technical support perspective, I conducted hands-on verification using the **Bitwarden CLI (`bw`)** on macOS.

This repository documents reusable automation scripts designed for restricted customer environments where external JSON parsers (such as `jq` or `python`) cannot be installed.

Bitwardenのゼロ知識暗号化アーキテクチャおよびシークレットのライフサイクル管理（作成・読取・更新・破棄）を顧客導入・テクニカルサポートの視点から理解するため、macOS環境でBitwarden CLIの動作検証を行いました。外部ツールを追加インストールできない制限環境を想定した自動化スクリプトも公開しています。

* **Environment**: macOS / Bitwarden CLI (`bw`) / POSIX Standard Utilities (`grep`, `sed`, `awk`) & Native `osascript`

---

## 📂 Repository Structure / 構成一覧

* **[`scripts/fetch_secret.sh`](./scripts/fetch_secret.sh)** *(Read)*
  * Secure secret retrieval script using `grep | sed | awk` for UUID extraction and automatic vault locking (`bw lock`).
  * 標準コマンドのみでUUIDを特定し、パスワード取得後に自動ロックを行うセキュア取得スクリプト。
* **[`scripts/create_item.sh`](./scripts/create_item.sh)** *(Create)*
  * Automated item creation script combining `bw generate`, native `osascript` JSON templating, and `bw encode`.
  * パスワード自動生成とJSONテンプレート加工・Base64エンコードを組み合わせたアイテム新規登録スクリプト。
* **[`scripts/update_item.sh`](./scripts/update_item.sh)** *(Update)*
  * Automated secret rotation/update script that fetches an existing item by UUID, safely initializes/updates its `login` object, and applies changes via `bw edit item`.
  * 既存アイテムのUUIDを特定し、`login` データの有無を安全にチェックした上でパスワードを上書き更新するスクリプト。

---

## 💡 Key Technical Insights for Customer Support / サポート・導入視点の気づき

1. **Session Lifecycle & Process Scope (`login/logout` vs. `unlock/lock`)**
   * **`bw login` / `bw logout`**: Establishes or terminates server connection and local encrypted cache (requires full authentication & 2FA).
   * **`bw unlock` / `bw lock`**: Decrypts or locks the local vault using the master password, issuing a temporary random `BW_SESSION` key.
   * **Subshell Scope**: Exporting `BW_SESSION` inside a shell script isolates the session to that script's execution, whereas exporting it directly in an interactive terminal persists across multiple manual commands until locked.
2. **Base64 Encoding Requirement (`bw encode`)**
   * Bitwarden CLI requires JSON payloads to be Base64-encoded via `bw encode` before passing them to `bw create` or `bw edit`, preventing shell misinterpretation of special characters (`"`, `\$`, `\`, `&`) inside passwords.
3. **Script & CI/CD Integration (`--raw` & `--passwordenv`)**
   * The `--raw` flag suppresses human-readable instructions so pure values can be passed cleanly to variables.
   * For headless CI/CD pipelines, `--passwordenv` (paired with Organization API Keys) enables non-interactive execution.
4. **Item Identification Best Practices (`name` vs. `id`)**
   * Querying by `name` risks `More than one result was found` errors when duplicate names exist. Targeting the immutable UUID (`id`) ensures reliable automation.
5. **Environment-Agnostic Parsing & Full Paths**
   * Using OS-native utilities (`grep`, `sed`, `awk`, `osascript`) and explicit full paths avoids dependency issues and `command not found` errors in restricted customer environments.

---

## 🚀 Future Roadmap / 今後の検証予定
* Non-interactive authentication using Organization API Keys (`BW_CLIENTID` & `BW_CLIENTSECRET`).
* Bulk folder creation and item migration workflows using CSV preprocessing and CLI batch scripts.
* Containerized deployment overview (Docker) for self-hosted Bitwarden environments.
