## RENAMED Requirements

- FROM: `### Requirement: Wave 1 一次性遷移腳本`
- TO: `### Requirement: Scoop 到 external 的一次性遷移腳本`
- FROM: `### Requirement: SSH workaround 檔案於 Wave 1 後移除`
- TO: `### Requirement: SSH workaround 檔案於 scoop-to-external 遷移後移除`
- FROM: `### Requirement: Scoop 清理腳本（合併 Wave 2–7、11、12a）`
- TO: `### Requirement: Scoop 清理腳本`

## REMOVED Requirements

### Requirement: Zellij 在 Windows 上由 chezmoi-external 安裝
**Reason**: 十三個工具各一條、格式相同，下載網址與版本與 `.chezmoiexternal.toml` 重複，易飄移。
**Migration**: 併入「Windows 上的 CLI 工具由 chezmoi-external 提供」；各工具的特殊約束在該要求的表內。

### Requirement: uv 在 Windows 上由 chezmoi-external 安裝
**Reason**: 十三個工具各一條、格式相同，下載網址與版本與 `.chezmoiexternal.toml` 重複，易飄移。
**Migration**: 併入「Windows 上的 CLI 工具由 chezmoi-external 提供」；各工具的特殊約束在該要求的表內。

### Requirement: ripgrep 在 Windows 上由 chezmoi-external 安裝
**Reason**: 十三個工具各一條、格式相同，下載網址與版本與 `.chezmoiexternal.toml` 重複，易飄移。
**Migration**: 併入「Windows 上的 CLI 工具由 chezmoi-external 提供」；各工具的特殊約束在該要求的表內。

### Requirement: kubectl 在 Windows 上由 chezmoi-external 安裝
**Reason**: 十三個工具各一條、格式相同，下載網址與版本與 `.chezmoiexternal.toml` 重複，易飄移。
**Migration**: 併入「Windows 上的 CLI 工具由 chezmoi-external 提供」；各工具的特殊約束在該要求的表內。

### Requirement: kubelogin 在 Windows 上由 chezmoi-external 安裝
**Reason**: 十三個工具各一條、格式相同，下載網址與版本與 `.chezmoiexternal.toml` 重複，易飄移。
**Migration**: 併入「Windows 上的 CLI 工具由 chezmoi-external 提供」；各工具的特殊約束在該要求的表內。

### Requirement: yt-dlp 在 Windows 上由 chezmoi-external 安裝
**Reason**: 十三個工具各一條、格式相同，下載網址與版本與 `.chezmoiexternal.toml` 重複，易飄移。
**Migration**: 併入「Windows 上的 CLI 工具由 chezmoi-external 提供」；各工具的特殊約束在該要求的表內。

### Requirement: hugo (extended) 在 Windows 上由 chezmoi-external 安裝
**Reason**: 十三個工具各一條、格式相同，下載網址與版本與 `.chezmoiexternal.toml` 重複，易飄移。
**Migration**: 併入「Windows 上的 CLI 工具由 chezmoi-external 提供」；各工具的特殊約束在該要求的表內。

### Requirement: nexttrace 在 Windows 上由 chezmoi-external 安裝
**Reason**: 十三個工具各一條、格式相同，下載網址與版本與 `.chezmoiexternal.toml` 重複，易飄移。
**Migration**: 併入「Windows 上的 CLI 工具由 chezmoi-external 提供」；各工具的特殊約束在該要求的表內。

### Requirement: golangci-lint 在 Windows 上由 chezmoi-external 安裝
**Reason**: 十三個工具各一條、格式相同，下載網址與版本與 `.chezmoiexternal.toml` 重複，易飄移。
**Migration**: 併入「Windows 上的 CLI 工具由 chezmoi-external 提供」；各工具的特殊約束在該要求的表內。

### Requirement: docker CLI 在 Windows 上由 chezmoi-external 安裝
**Reason**: 十三個工具各一條、格式相同，下載網址與版本與 `.chezmoiexternal.toml` 重複，易飄移。
**Migration**: 併入「Windows 上的 CLI 工具由 chezmoi-external 提供」；各工具的特殊約束在該要求的表內。

### Requirement: docker-compose 在 Windows 上由 chezmoi-external 安裝
**Reason**: 十三個工具各一條、格式相同，下載網址與版本與 `.chezmoiexternal.toml` 重複，易飄移。
**Migration**: 併入「Windows 上的 CLI 工具由 chezmoi-external 提供」；各工具的特殊約束在該要求的表內。

### Requirement: ffmpeg 套件在 Windows 上由 chezmoi-external 安裝
**Reason**: 十三個工具各一條、格式相同，下載網址與版本與 `.chezmoiexternal.toml` 重複，易飄移。
**Migration**: 併入「Windows 上的 CLI 工具由 chezmoi-external 提供」；各工具的特殊約束在該要求的表內。

### Requirement: dos2unix 在 Windows 上由 chezmoi-external 單檔提供
**Reason**: 十三個工具各一條、格式相同，下載網址與版本與 `.chezmoiexternal.toml` 重複，易飄移。
**Migration**: 併入「Windows 上的 CLI 工具由 chezmoi-external 提供」；各工具的特殊約束在該要求的表內。

### Requirement: curl 不再由 dotfiles 安裝
**Reason**: 十條「不再經由 Scoop 安裝」各自重述同一規則，且多條指名只剩 Log-Skip 的腳本。
**Migration**: 併入「已移出 Scoop 的工具不得再由 install 腳本經 Scoop 安裝」。

### Requirement: wget 不再由 dotfiles 在 Windows 上安裝
**Reason**: 十條「不再經由 Scoop 安裝」各自重述同一規則，且多條指名只剩 Log-Skip 的腳本。
**Migration**: 併入「已移出 Scoop 的工具不得再由 install 腳本經 Scoop 安裝」。

### Requirement: clink 不再由 dotfiles 安裝
**Reason**: 十條「不再經由 Scoop 安裝」各自重述同一規則，且多條指名只剩 Log-Skip 的腳本。
**Migration**: 併入「已移出 Scoop 的工具不得再由 install 腳本經 Scoop 安裝」。

### Requirement: dark 不再由 dotfiles 安裝（軟脫管）
**Reason**: 十條「不再經由 Scoop 安裝」各自重述同一規則，且多條指名只剩 Log-Skip 的腳本。
**Migration**: 併入「已移出 Scoop 的工具不得再由 install 腳本經 Scoop 安裝」。

### Requirement: vimtutor 不再由 dotfiles 安裝（軟脫管）
**Reason**: 十條「不再經由 Scoop 安裝」各自重述同一規則，且多條指名只剩 Log-Skip 的腳本。
**Migration**: 併入「已移出 Scoop 的工具不得再由 install 腳本經 Scoop 安裝」。

### Requirement: winget 不再由 dotfiles 安裝
**Reason**: 十條「不再經由 Scoop 安裝」各自重述同一規則，且多條指名只剩 Log-Skip 的腳本。
**Migration**: 併入「已移出 Scoop 的工具不得再由 install 腳本經 Scoop 安裝」。

### Requirement: winget-ps 不再由 dotfiles 安裝
**Reason**: 十條「不再經由 Scoop 安裝」各自重述同一規則，且多條指名只剩 Log-Skip 的腳本。
**Migration**: 併入「已移出 Scoop 的工具不得再由 install 腳本經 Scoop 安裝」。

### Requirement: lens 移出 chezmoi 管理（soft-unmanage）
**Reason**: 十條「不再經由 Scoop 安裝」各自重述同一規則，且多條指名只剩 Log-Skip 的腳本。
**Migration**: 併入「已移出 Scoop 的工具不得再由 install 腳本經 Scoop 安裝」。

### Requirement: Windows 上 vim 不再經由 Scoop
**Reason**: 十條「不再經由 Scoop 安裝」各自重述同一規則，且多條指名只剩 Log-Skip 的腳本。
**Migration**: 併入「已移出 Scoop 的工具不得再由 install 腳本經 Scoop 安裝」。

### Requirement: install-fonts 不再經 Scoop 安裝字型
**Reason**: 十條「不再經由 Scoop 安裝」各自重述同一規則，且多條指名只剩 Log-Skip 的腳本。
**Migration**: 併入「已移出 Scoop 的工具不得再由 install 腳本經 Scoop 安裝」。

## MODIFIED Requirements

### Requirement: Scoop 到 external 的一次性遷移腳本
`run_once_after_migrate-scoop-to-external.ps1.tmpl` SHALL 在 Windows 上執行一次性遷移：（1）卸載已存在的 scoop starship/zellij/uv/jq/ripgrep；（2）調整 User PATH 確保 `~/.local/bin` 早於 `~/scoop/shims`。腳本為冪等：若 scoop 未安裝對應套件、或 PATH 順序已正確，對應步驟視為 no-op。

#### Scenario: 已安裝 scoop 套件被卸載
- **WHEN** chezmoi apply 在 Windows 執行，且 `scoop list starship`（或其他 4 個）回報已安裝
- **THEN** 腳本執行 `scoop uninstall <pkg>`，scoop apps 目錄該套件被移除

#### Scenario: scoop 套件未安裝時 no-op
- **WHEN** chezmoi apply 在 Windows 執行，且 `scoop list <pkg>` 回報未安裝
- **THEN** 腳本不執行 `scoop uninstall`，繼續處理 PATH

#### Scenario: User PATH 重排
- **WHEN** User PATH 中 `~/.local/bin` 的索引位置晚於 `~/scoop/shims`，或 `~/.local/bin` 不在 PATH 中
- **THEN** 腳本將 `~/.local/bin` 移除（若已在）並重新插入到 `~/scoop/shims` 之前；其他 PATH 條目原樣保留

#### Scenario: User PATH 順序已正確時 no-op
- **WHEN** User PATH 中 `~/.local/bin` 已位於 `~/scoop/shims` 之前
- **THEN** 腳本不修改 PATH

#### Scenario: PATH 變更後提示重開 session
- **WHEN** 腳本修改了 User PATH
- **THEN** 印出 warning 提醒使用者重開 terminal/SSH session 以讓變更生效

### Requirement: SSH workaround 檔案於 scoop-to-external 遷移後移除
`Documents/exact__shared-profile.d/35-scoop-ssh-shims.ps1` SHALL 在 scoop-to-external 遷移完成後從 chezmoi source 移除；同時 `90-prompt.ps1` 中 starship 的 shim-bypass 邏輯 SHALL 簡化為標準的 `starship init powershell` 呼叫。

#### Scenario: 35-scoop-ssh-shims.ps1 不再存在於 source
- **WHEN** chezmoi apply 執行
- **THEN** target `~/Documents/PowerShell/_shared-profile.d/35-scoop-ssh-shims.ps1` 不存在（chezmoi 因 source 已移除而清理 target）

#### Scenario: 90-prompt.ps1 starship 啟動使用標準寫法
- **WHEN** PowerShell session 載入 `90-prompt.ps1`
- **THEN** 透過 `Get-Command starship` 解析（會走 PATH，命中 `~/.local/bin/starship.exe`），呼叫 `starship init powershell --print-full-init` 並 `Invoke-Expression`，不再有 shim 路徑字串替換邏輯

#### Scenario: 90-prompt.ps1 保留 OSC 9;9 directory tracking
- **WHEN** PowerShell session 載入 `90-prompt.ps1`
- **THEN** `Invoke-Starship-PreCommand` 函式仍被定義，OSC 9;12/9;9 escape sequence 仍輸出，Windows Terminal duplicate-pane 仍能繼承目錄

### Requirement: Scoop 清理腳本

`run_once_after_migrate-scoop-cleanup.ps1.tmpl` SHALL 在 Windows 上以單一「套件 → 移除理由」資料表驅動，卸載下列已改由 `.chezmoiexternal.toml` 或 OS 內建取代的 scoop 套件：

`kubectl`、`kubelogin`、`yt-dlp`、`hugo`、`hugo-extended`、`nexttrace`、`golangci-lint`、`gopass`、`curl`、`wget`、`clink`、`winget`、`winget-ps`、`docker`、`docker-compose`、`ffmpeg`、`vim`、`jdtls`、`dos2unix`。

卸載 SHALL 不論該套件原先是 dotfiles 安裝或使用者手動安裝。

腳本 SHALL 為冪等：某套件未由 scoop 安裝時該項視為 no-op；`Get-Command scoop` 回 not found 時印警告並整支 return。

腳本 SHALL NOT 卸載下列 soft-unmanaged 套件，無論其安裝狀態：`dark`、`vimtutor`、`lazydocker`、`lens`。

腳本 SHALL NOT 修改 User PATH（PATH 排序為 `run_once_after_migrate-scoop-to-external.ps1.tmpl` 的責任），且 SHALL NOT 觸及 `~/.local/bin`。

腳本 SHALL NOT 主動清理 gvim 右鍵選單 registry 項目。

僅 `jdtls` 一項 SHALL 額外清除殘留於 `~/scoop/shims` 的 shim（`jdtls`、`jdtls.exe`、`jdtls.cmd`、`jdtls.shim`、`jdtls.ps1`），且該清除 SHALL 於 scoop 未安裝 jdtls 時仍執行，以免過期 shim 與 `~/.local/bin/jdtls.cmd` 競爭。其餘套件 SHALL NOT 觸碰 `~/scoop/shims`。

資料表中每項的移除理由 SHALL 於執行時印出為該段落的目的。

#### Scenario: 已安裝的表列套件被卸載
- **WHEN** chezmoi apply 在 Windows 執行，且 `scoop list <pkg>` 回報已安裝（pkg 屬於上列清單）
- **THEN** 腳本執行 `scoop uninstall <pkg>`，scoop apps 目錄該套件被移除

#### Scenario: 表列套件未安裝時 no-op
- **WHEN** chezmoi apply 在 Windows 執行，且 `scoop list <pkg>` 回報未安裝
- **THEN** 腳本不執行 `scoop uninstall`，繼續處理下一項

#### Scenario: scoop 未安裝時整支 skip
- **WHEN** chezmoi apply 在 Windows 執行，且 `Get-Command scoop` 回 not found
- **THEN** 腳本印警告訊息並 return，不嘗試任何 scoop 命令，且仍印出結束 banner

#### Scenario: soft-unmanaged 套件不被卸載
- **WHEN** chezmoi apply 在 Windows 執行，且 `dark`、`vimtutor`、`lazydocker`、`lens` 任一已由 scoop 安裝
- **THEN** 腳本 SHALL NOT 對其執行 `scoop uninstall`

#### Scenario: jdtls 殘留 shim 被清除（含未安裝情境）
- **WHEN** chezmoi apply 在 Windows 執行，且 `scoop list jdtls` 回報未安裝，但 `~/scoop/shims/jdtls.cmd` 存在
- **THEN** 腳本不執行 `scoop uninstall`，但仍移除該殘留 shim；`~/.local/bin/jdtls.cmd` 不受影響

#### Scenario: 非 jdtls 套件不觸碰 scoop shims
- **WHEN** 腳本處理 `vim`（已卸載完成）
- **THEN** 腳本 SHALL NOT 刪除 `~/scoop/shims` 下任何檔案

#### Scenario: User PATH 不被本腳本修改
- **WHEN** 清理腳本執行
- **THEN** User PATH 環境變數值維持不變

#### Scenario: 移除理由於 apply 輸出可見
- **WHEN** 腳本處理 `docker`
- **THEN** 輸出含一行說明其移除理由（CLI 已改由 chezmoi-external 於 `~/.local/bin/docker.exe` 提供）的段落目的

## ADDED Requirements

### Requirement: Windows 上的 CLI 工具由 chezmoi-external 提供

Windows 上下列工具 SHALL 由 `.chezmoiexternal.toml` 下載 pinned 版本，落地於 `~/.local/bin/<tool>.exe`，不經由 Scoop：zellij、uv、ripgrep（`rg.exe`）、kubectl、kubelogin、yt-dlp、hugo、nexttrace、golangci-lint、docker、docker-compose、ffmpeg（含 `ffprobe.exe`、`ffplay.exe`）、dos2unix。各項的下載網址、asset 名稱、archive 內路徑與版本變數以 `.chezmoiexternal.toml` 為準。本要求只記載該檔看不出原因的約束：

| 工具 | 約束 |
|---|---|
| hugo | 一律用 extended variant（含 SASS/SCSS），SHALL NOT 另裝 vanilla hugo |
| kubectl | 來源為 Kubernetes 官方 CDN `dl.k8s.io`，版本以 `$kubectlVersion` pin |
| kubelogin | 來源 SHALL 為 `int128/kubelogin`，SHALL NOT 用 `Azure/kubelogin`（後者為 Azure AD 專用、不含 kubectl plugin）。從 zip 根目錄抽 `kubelogin.exe`，並從同一個 zip 另抽一份為 `kubectl-oidc_login.exe`，以 kubectl plugin 命名慣例提供 `kubectl oidc-login` |
| yt-dlp | 裸 `yt-dlp.exe`；版本為 CalVer `YYYY.MM.DD`，無 `v` prefix |
| docker | 來源為 Docker Inc. 官方靜態映像 `download.docker.com`；只抽 `docker/docker.exe`，SHALL NOT 抽 `dockerd.exe` |
| docker-compose | 裸 `docker-compose-windows-x86_64.exe`；URL tag 帶 `v` prefix |
| golangci-lint | archive 內部路徑含版本字串，須與 url 用同一個 `$ver` 變數 |
| ffmpeg | 三隻 binary 以 `archive-file` × 3 entries 共用同一個 zip URL。版本以 `$ffmpegTag`（dated autobuild tag）與 `$ffmpegAsset`（含 git-describe 後綴的 asset 檔名）pin；dated tag 與 `latest` rolling tag 的 asset 命名不同，SHALL NOT 用 `latest` |
| dos2unix | 以 `archive-file` 只抽單檔 `bin/dos2unix.exe`；mac2unix、unix2dos、unix2mac 不抽 |

#### Scenario: Windows 上下載 CLI 工具

- **WHEN** chezmoi apply 在 Windows 執行
- **THEN** 上列每個工具的 `~/.local/bin/<tool>.exe` SHALL 由 `.chezmoiexternal.toml` 落地並設為 executable

#### Scenario: kubelogin 同時提供 kubectl plugin

- **WHEN** chezmoi apply 在 Windows 執行
- **THEN** `~/.local/bin/kubectl-oidc_login.exe` SHALL 存在
- **AND** `kubectl plugin list` SHALL 列出 `kubectl-oidc_login`

#### Scenario: dockerd.exe 不落地

- **WHEN** chezmoi apply 在 Windows 執行
- **THEN** `~/.local/bin/dockerd.exe` SHALL NOT 存在

#### Scenario: SSH session 下可直接啟動

- **WHEN** 經由 Tailscale + Win32-OpenSSH 連入 Windows，於 PowerShell 執行 `zellij`
- **THEN** SHALL 解析到 `~/.local/bin/zellij.exe` 並正常啟動，不需要 PATH 重寫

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
| 兩個 Nerd Font | 由 `.chezmoiexternal.toml` 與 `run_once_register-fonts.ps1.tmpl` 提供；`run_once_install-fonts.ps1.tmpl` 可保留註解標明此事 |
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
