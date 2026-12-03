## MODIFIED Requirements

### Requirement: Go 安裝不經由 Scoop

系統 SHALL 在 Windows 由 `run_install-00-opt-archives.ps1.tmpl` 以 `$goVersion` 指定的版本，從 go.dev 下載 `go<version>.windows-amd64.zip` 並落地 `~/.local/opt/go`，將 `~/.local/opt/go/bin` 加入 PATH。系統 MUST NOT 再經由 Scoop 安裝 go。

#### Scenario: Go 由 opt-archives 腳本提供
- **WHEN** chezmoi apply 完成
- **THEN** `~/.local/opt/go/bin/go.exe` 存在且為真實檔（非 reparse point），`go version` 回報 ≥ `goMinVersion`

#### Scenario: 不再有 scoop go
- **WHEN** migration 完成後檢查
- **THEN** `scoop list` 不含 `go124`，且 `~/scoop/shims/go.exe` 不存在
