## MODIFIED Requirements

### Requirement: GPG / pass / gopass 已退役並主動移除
corp-ssh、claude-zai 與 corp GitLab token 自 2026-09-29 起改讀 Bitwarden，所以 dotfiles SHALL NOT 再安裝 GnuPG、gopass，也 SHALL NOT 再部署 gpg-agent 快取 helper（`gpg-cache-warm`、`gpg-cache-keepalive`、`pinentry-timeout`）與其 systemd user unit。已 apply 過的機器 SHALL 由腳本主動移除：刪掉 source 只會停止管理，不會移除已部署的東西。keepalive timer、其 service 與 `gpg-cache-keepalive` helper 可能仍在執行，SHALL 由 `.chezmoiremove` 移除；`gpg-cache-warm`、`pinentry-timeout` 與 `gopass.exe` 無人呼叫，SHALL 列入 `retire-leftovers` skill 的清單。

使用者資料 SHALL NOT 被自動刪除：`~/.gnupg`、`~/.password-store` 與 gopass store 留給使用者手動處理。

#### Scenario: WSL 上停用 keepalive timer
- **WHEN** chezmoi apply 在曾啟用 `gpg-cache-keepalive.timer` 的 Linux 機器上執行
- **THEN** `run_once_before_retire-gpg-cache-keepalive.sh.tmpl` 先 `systemctl --user disable --now` 這個 timer，`.chezmoiremove` 再移除 `gpg-cache-keepalive` helper 與 unit 檔

#### Scenario: Windows 上移除 GnuPG 與 gopass
- **WHEN** chezmoi apply 在 Windows 上執行
- **THEN** `~/.local/bin/gopass.exe` 出現在 `retire.sh list`；`run_once_after_retire-gnupg.ps1.tmpl` 解除安裝 `~/.local/opt/gnupg`，並從 User PATH 移除它的 `bin`、刪掉 User `GNUPGHOME`

#### Scenario: Windows 上 gopass 不再經由 Scoop
- **WHEN** 在 Windows 上的 `run_once_install-cli-tools.ps1.tmpl` 執行
- **THEN** 該腳本 SHALL NOT 呼叫 `Install-ScoopPackage "gopass"`
