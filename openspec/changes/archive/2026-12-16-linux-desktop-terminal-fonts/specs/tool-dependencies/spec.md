## MODIFIED Requirements

### Requirement: 兩個 Nerd Font 由 chezmoi-external archive 提供並由 register 腳本 per-user 安裝（soft-unmanage）
`.chezmoiexternal.toml` SHALL 以 `type = "archive"` 取得 `cascadiacode-nf-mono`（CascadiaCode.zip，nerd-fonts pinned 版本）與 `jetbrains-mono`（JetBrainsMono pinned 版本，`extract_dir = "fonts/ttf"`）至 `~/.local/share/fonts/<name>`，適用於 Windows 與原生 Linux（`.isWSL` 為 `false`）；WSL 與 macOS SHALL NOT 取得。`run_once_register-fonts.ps1.tmpl` SHALL 複製 scoop 的 per-user 字型安裝：對 cascadia 取 `*NerdFontMono-*`、對 jetbrains 取 `*.ttf`，複製到 `%LOCALAPPDATA%\Microsoft\Windows\Fonts`、設 AppContainer ACL（SID `S-1-15-2-1`/`S-1-15-2-2` ReadAndExecute）、註冊 `HKCU\SOFTWARE\Microsoft\Windows NT\CurrentVersion\Fonts` name `"<basename> (TrueType)"` = 完整路徑。腳本 SHALL 為冪等（`-Force`，已存在的 `.ttf` 因使用中鎖檔故只在缺檔時複製）。本變更採 soft-unmanage：SHALL NOT `scoop uninstall` 任一字型（scoop 字型 install 為複製，uninstall 會刪掉實際安裝的字型）。原生 Linux 的快取重建與 Ptyxis 設定見 `linux-desktop-terminal-font`。

#### Scenario: Windows 上取得字型 zip 並註冊
- **WHEN** chezmoi apply 在 Windows 執行
- **THEN** `~/.local/share/fonts/cascadiacode-nf-mono` 與 `~/.local/share/fonts/jetbrains-mono` 存在；register 腳本將對應 `.ttf` 複製到 `%LOCALAPPDATA%\Microsoft\Windows\Fonts` 並註冊於 HKCU Fonts

#### Scenario: 既有字型安裝下冪等
- **WHEN** 字型已安裝+註冊（本機現況）
- **THEN** register 腳本重寫註冊為 no-op 效果、跳過鎖檔複製，不報錯，不重複堆疊

#### Scenario: 字型 soft-unmanage（不 scoop uninstall）
- **WHEN** 機器上曾由 scoop 安裝字型
- **THEN** 本變更 SHALL NOT 執行 `scoop uninstall cascadiacode-nf-mono` 或 `scoop uninstall jetbrains-mono`；既有安裝維持現狀

#### Scenario: 原生 Linux 取得字型 zip
- **WHEN** chezmoi apply 在 `.isWSL` 為 `false` 的 Linux 執行
- **THEN** 兩個字型目錄由 external 提供，且不執行任何 Windows 註冊腳本

#### Scenario: WSL 與 macOS 不取得字型
- **WHEN** chezmoi apply 在 WSL 或 macOS 執行
- **THEN** `.chezmoiexternal.toml` 不含這兩個字型 entry
