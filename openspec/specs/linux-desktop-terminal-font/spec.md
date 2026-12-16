# linux-desktop-terminal-font Specification

## Purpose
TBD - created by archiving change linux-desktop-terminal-fonts. Update Purpose after archive.
## Requirements
### Requirement: 原生 Linux desktop SHALL 取得兩個 Nerd Font 並重建字型快取
`.chezmoiexternal.toml` SHALL 在 `.chezmoi.os` 為 `linux`、`.isWSL` 為 `false`，且 `lookPath "ptyxis"` 有結果時，與 Windows 使用同一組 `cascadiacode-nf-mono` 與 `jetbrains-mono` entry 與同一組 pinned 版本變數。WSL 與 macOS SHALL NOT 產生這兩個 entry。`run_onchange_after_configure-ptyxis-font.sh.tmpl` SHALL 在字型 extract 之後以 `fc-cache -f ~/.local/share/fonts` 重建快取；`fc-cache` 不存在時 SHALL 印 `log_skip` 並繼續。

#### Scenario: 原生 Linux 上取得字型
- **WHEN** chezmoi apply 在 `.isWSL` 為 `false` 且 PATH 上有 `ptyxis` 的 Linux 執行
- **THEN** `~/.local/share/fonts/cascadiacode-nf-mono` 與 `~/.local/share/fonts/jetbrains-mono` 由 external 提供，且 `fc-list` 列得到 `CaskaydiaCove Nerd Font Mono`

#### Scenario: 沒有 Ptyxis 的 Linux 不下載字型
- **WHEN** chezmoi apply 在 `.isWSL` 為 `false` 但 PATH 上沒有 `ptyxis` 的 Linux 執行（server、容器）
- **THEN** `.chezmoiexternal.toml` 渲染結果不含任一字型 entry，不新增任何網路下載，也不新增可使 apply 失敗的相依

#### Scenario: WSL 不取得字型
- **WHEN** chezmoi apply 在 `.isWSL` 為 `true` 的 Linux 執行
- **THEN** `.chezmoiexternal.toml` 渲染結果不含任一字型 entry，與本變更之前逐字相同

#### Scenario: 版本號只有一處
- **WHEN** Renovate 更新 `$cascadiaNfVersion` 或 `$jetbrainsMonoVersion`
- **THEN** Windows 與原生 Linux 的 URL 同時改用新版本，且每個變數只有一個 `# renovate:` 註記

### Requirement: Ptyxis 字型設定 SHALL 完整設定兩個 key 並讀回確認
腳本 SHALL 在 `gsettings list-schemas` 含 `org.gnome.Ptyxis` 時，把 `org.gnome.Ptyxis use-system-font` 設為 `false`，並把 `org.gnome.Ptyxis font-name` 設為 `CaskaydiaCove Nerd Font Mono 13`。兩個 key 都 SHALL 在寫入後讀回；任一不符 SHALL 印 `log_warn` 並附手動指令。`use-system-font` 預設為 `true`，只設 `font-name` 會被忽略，因此兩個 key SHALL 同時設定。字型字串 SHALL 以字面值寫在腳本內，使變更字型會重新觸發 `run_onchange_`。

#### Scenario: 全新機器上設定生效
- **WHEN** 原生 Linux 上 Ptyxis 的兩個 key 都是預設值，apply 執行該腳本
- **THEN** `gsettings get org.gnome.Ptyxis use-system-font` 回傳 `false`，`font-name` 回傳 `'CaskaydiaCove Nerd Font Mono 13'`

#### Scenario: 字型不存在時不選它
- **WHEN** `fc-list` 找不到 `CaskaydiaCove Nerd Font Mono`
- **THEN** 腳本印 `log_warn`（說明字型尚未被 fontconfig 看到，並印出兩行手動 `gsettings` 指令；SHALL NOT 建議「再跑一次 apply」，因為 `run_onchange_` 在內容不變時不會重跑），SHALL NOT 寫入任何 gsettings key，並 `exit 0`（選到不存在的字型會讓 Ptyxis 退回備用字型）

#### Scenario: 沒有 Ptyxis 時略過
- **WHEN** `gsettings list-schemas` 不含 `org.gnome.Ptyxis`（例如 server 或其他終端機）
- **THEN** 腳本印 `log_skip` 並 `exit 0`，不寫入任何 gsettings

#### Scenario: 沒有使用者 D-Bus 時不假成功
- **WHEN** 環境沒有 `DBUS_SESSION_BUS_ADDRESS`，且 `/run/user/$UID/bus` 不存在
- **THEN** 腳本 SHALL NOT 呼叫 `gsettings set`（否則 gsettings 退回記憶體 backend 而「成功」卻未儲存），改印 `log_warn` 說明需在桌面 session 內重跑，並 `exit 0`

#### Scenario: 從 ssh 執行仍可設定
- **WHEN** apply 從 ssh 執行、未設定 D-Bus 變數，但 `/run/user/$UID/bus` 存在
- **THEN** 腳本 SHALL 自行匯出 `XDG_RUNTIME_DIR` 與 `DBUS_SESSION_BUS_ADDRESS` 後再呼叫 `gsettings`

### Requirement: 該腳本 SHALL 對其他 OS 零影響且不得使 apply 失敗
腳本 SHALL 以 `{{- if and (eq .chezmoi.os "linux") (not .isWSL) (lookPath "ptyxis") -}}` 包住整個 body，使其在 WSL、Windows、macOS，以及沒有 `ptyxis` 的 Linux 渲染為空字串（之後才裝 Ptyxis 時，渲染由空變非空，雜湊改變，腳本自動補跑）。external 與腳本 SHALL 使用同一個條件。腳本 SHALL 為 `run_onchange_after_` 前綴，且 SHALL NOT 使用純 `run_`。腳本 SHALL NOT 以任何方式結束 Ptyxis 程序。任一步失敗 SHALL 只印 `log_warn` 並 `exit 0`。

#### Scenario: 其他 OS 上腳本不存在
- **WHEN** 在 Windows、WSL 或 macOS 上對本 repo 執行 `chezmoi apply --dry-run --verbose`
- **THEN** 輸出不列出該腳本，其他 target 與本變更之前相同

#### Scenario: Ptyxis 正在執行
- **WHEN** apply 在 Ptyxis 視窗內執行，該 Ptyxis 程序啟動於字型安裝之前
- **THEN** 腳本 SHALL NOT 結束該程序，改印 `log_warn` 說明需結束 `ptyxis` 程序後重開才會載入新字型

#### Scenario: gsettings 寫入失敗
- **WHEN** `gsettings set` 回傳非零或讀回值不符
- **THEN** 腳本印 `log_warn`（含手動指令），以 0 結束，apply 其餘 target 照常部署

