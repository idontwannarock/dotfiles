## MODIFIED Requirements

### Requirement: Starship 安裝腳本支援 macOS 與 Linux
macOS 上 starship SHALL 由 `run_once_install-01-runtimes.sh.tmpl` 以 Homebrew 安裝。Linux 與 Windows 上 starship SHALL 由 `.chezmoiexternal.toml` 從 GitHub Release 下載 pinned 版本：Linux 抽出 `starship-<arch>-unknown-linux-musl.tar.gz` 的 `starship` 至 `~/.local/bin/starship`；Windows 抽出 `starship-x86_64-pc-windows-msvc.zip` 的 `starship.exe` 至 `~/.local/bin/starship.exe`，不再經由 Scoop。Linux 與 Windows SHALL 共用同一個 `$starshipVersion` 變數。

#### Scenario: macOS 上安裝 starship
- **WHEN** chezmoi apply 在 macOS 執行，且 starship 未安裝
- **THEN** 使用 `brew install starship` 安裝

#### Scenario: Linux 上安裝 starship
- **WHEN** chezmoi apply 在 Linux（WSL）執行
- **THEN** `.chezmoiexternal.toml` 從 GitHub Release 下載 pinned 版本的 `starship-<arch>-unknown-linux-musl.tar.gz`（`amd64` → `x86_64`、`arm64` → `aarch64`），抽出 `starship` 至 `~/.local/bin/`，設為 executable

#### Scenario: 不支援的 Linux 架構不下載
- **WHEN** chezmoi apply 在 Linux 執行，且 `.chezmoi.arch` 不是 `amd64` 或 `arm64`
- **THEN** `.chezmoiexternal.toml` SHALL NOT 產生 starship entry，`chezmoi apply` 不因 starship 下載失敗而中斷

#### Scenario: Linux 上不再呼叫官方 installer
- **WHEN** 在 Linux 上的 `run_once_install-01-runtimes.sh.tmpl` 執行
- **THEN** 該腳本 SHALL NOT 呼叫 `https://starship.rs/install.sh`

#### Scenario: Linux 與 Windows 共用版本號
- **WHEN** Renovate 更新 `$starshipVersion`
- **THEN** Linux 與 Windows 的 starship external URL 都改用新版本，且該變數只有一個 `# renovate:` 註記

#### Scenario: Windows 上下載 starship binary
- **WHEN** chezmoi apply 在 Windows 執行
- **THEN** `.chezmoiexternal.toml` 從 GitHub Release 下載 pinned 版本的 `starship-x86_64-pc-windows-msvc.zip`，抽出 `starship.exe` 至 `~/.local/bin/`，設為 executable

#### Scenario: Windows 上 starship 不再經由 Scoop
- **WHEN** 在 Windows 上執行任一 `run_once_install-*.ps1.tmpl`
- **THEN** 該腳本 SHALL NOT 呼叫 `Install-ScoopPackage "starship"`

### Requirement: 已移出 Scoop 的工具不得再由 install 腳本經 Scoop 安裝

Windows 上 `run_once_install-*.ps1.tmpl` SHALL NOT 呼叫 `Install-ScoopPackage` 或 `scoop install` 安裝下列工具：上一條要求列出的全部工具，以及下表各項。

| 工具 | 現況 |
|---|---|
| curl | 由 Win10 build 17063+ 內建的 `C:\Windows\System32\curl.exe` 與 Git for Windows 自帶的 `<git>\mingw64\bin\curl.exe` 提供 |
| wget | Windows 流程不呼叫 wget；`run_onchange_install-03-claude-config.sh.tmpl` 的 `curl \|\| wget` fallback 只在 Linux/macOS。需要者自行手動安裝 |
| clink | 無流程呼叫 `clink autorun install`；starship 已由 PowerShell、Git Bash、zsh 的 init 取代 |
| winget | 由 Win10 build 1809+ 與 Win11 內建的 `%LOCALAPPDATA%\Microsoft\WindowsApps\winget.exe` 提供 |
| winget-ps | 無 PowerShell script 載入 `Microsoft.WinGet.Client` 或呼叫其 cmdlet；PowerToys CommandNotFound 模組不受影響 |
| vim | 由 `.chezmoiexternal.toml` 整包安裝；install 腳本可保留註解指向 `run_once_after_migrate-scoop-cleanup.ps1.tmpl` |
| 兩個 Nerd Font | 由 `.chezmoiexternal.toml` 與 `run_once_register-fonts.ps1.tmpl` 提供 |
| dark、vimtutor、lens | 軟脫管（soft-unmanage）：不再安裝，但既有安裝 SHALL NOT 被卸載 |

Linux 與 macOS 上 curl 與 wget 的安裝 SHALL NOT 受本要求影響。

#### Scenario: install 腳本不安裝表列工具

- **WHEN** 在 Windows 上執行任一 `run_once_install-*.ps1.tmpl`
- **THEN** 該腳本 SHALL NOT 對表列工具呼叫 `Install-ScoopPackage` 或 `scoop install`

#### Scenario: 軟脫管工具的既有安裝保留

- **WHEN** Windows 機器上已有 scoop 安裝的 dark、vimtutor 或 lens
- **THEN** 任何腳本 SHALL NOT 卸載它們

#### Scenario: OS 內建 winget 接手

- **WHEN** 在 Win10 build 1809+ 或 Win11 上
- **THEN** `winget.exe` SHALL 由 `%LOCALAPPDATA%\Microsoft\WindowsApps\` 解析，不需 scoop shim

#### Scenario: Linux 與 macOS 不受影響

- **WHEN** 在 Linux 或 macOS 上執行對應的 install 腳本
- **THEN** curl 與 wget 的安裝流程 SHALL 照舊
