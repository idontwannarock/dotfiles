## MODIFIED Requirements

### Requirement: Claude Code 安裝腳本支援全平台
`run_install-02-claude-cli.sh.tmpl`（Unix）與 `run_install-02-claude-cli.ps1.tmpl`（Windows）SHALL 在對應平台以官方 native installer 安裝 Claude Code CLI，若 `~/.local/bin/claude` 已存在則跳過。

#### Scenario: macOS/Linux 上安裝 Claude Code
- **WHEN** chezmoi apply 在 macOS 或 Linux 執行，且 `~/.local/bin/claude` 不存在
- **THEN** 使用官方安裝方式安裝 Claude Code

#### Scenario: Windows 上安裝 Claude Code
- **WHEN** chezmoi apply 在 Windows 執行，且 `~/.local/bin/claude.exe` 不存在
- **THEN** 使用 PowerShell 安裝腳本安裝 Claude Code

## REMOVED Requirements

### Requirement: Fastfetch 安裝腳本支援 macOS 與 Linux

**Reason**: fastfetch 的安裝與設定同步已於 b063774 移除(shell profile 沒有使用),`run_once_install-fastfetch.sh.tmpl` 不存在。

**Migration**: 無。需要 fastfetch 的機器自行安裝。
