# Dotfiles

個人設定檔案集合，透過 [chezmoi](https://www.chezmoi.io/) 跨平台管理（Windows 11、macOS、Linux/WSL）。

---

## Bootstrap：各平台前置安裝

在使用 chezmoi 前，需先安裝 **git**、**chezmoi**，以及平台的套件管理器。

### macOS

```bash
# 1. 安裝 Xcode Command Line Tools（提供 git 和編譯工具）
xcode-select --install

# 2. 安裝 Homebrew
/bin/bash -c "$(curl -fsSL https://raw.githubusercontent.com/Homebrew/install/HEAD/install.sh)"

# 3. 安裝 chezmoi
brew install chezmoi
```

### Windows（PowerShell）

> **前提**：先裝好 **git**、**PowerShell 7（pwsh）** 與 **chezmoi**。
> - chezmoi 的 `.sh` interpreter 會自動偵測 Git for Windows（依序找
>   `~/.local/opt/git`、`C:\Program Files\Git`、scoop git），git 用 winget、官方安裝器
>   或 scoop 皆可，**不再硬依賴 scoop**。
> - chezmoi 對 `.ps1` run script 預設用 **pwsh** 執行（非 Windows 內建的 PowerShell 5.1），
>   且**無 fallback**：缺了 pwsh，第一個 `.ps1` 安裝腳本就會 `exec: "pwsh": not found` 而中止。
>   pwsh 之於 `.ps1` 等同 git 之於 `.sh`，故為手動前置條件。

```powershell
# 1. 安裝 git（winget 為 OS 內建，不需 scoop）
winget install Git.Git

# 2. 安裝 PowerShell 7（chezmoi 用它執行 .ps1 安裝腳本）
winget install Microsoft.PowerShell

# 3. 安裝 chezmoi
winget install twpayne.chezmoi
```

> **MSIX vs MSI**：`winget install Microsoft.PowerShell` 交付的是 **MSIX（Store）**版
> —— 它落在版本化的 `WindowsApps`、靠 App Execution Alias 上 PATH，且提權安裝會
> `0x80070005`。bootstrap 用它**完全堪用**（chezmoi 的 `.ps1` interpreter 靠 PATH 解析）。
> 若你偏好乾淨的 **MSI** 版（落 `C:\Program Files\PowerShell\7`、非 Store），winget 給不了，
> 需改用 [GitHub release](https://github.com/PowerShell/PowerShell/releases) 的
> `PowerShell-<ver>-win-x64.msi`（提權 `msiexec /i ... /qn`）。已是 MSIX 的機器可用部署到
> `~/.local/bin/switch-pwsh-to-msi.ps1` 的 helper（提權執行）一鍵切換；apply 期間也會偵測並提醒。

> scoop 為**選用**：僅在你要用它管理 GUI 應用程式時才需安裝
> （GUI app 清單維護於 [gist](https://gist.github.com/idontwannarock/cef42b856b878e718a2e402eb8e5d7e1)，不在本 repo）。chezmoi 本身不需要 scoop。

### Linux / WSL

```bash
# 1. 設定 passwordless sudo（chezmoi apply 的 install scripts 需要 sudo 安裝套件）
echo "$USER ALL=(ALL) NOPASSWD: ALL" | sudo tee /etc/sudoers.d/$USER
sudo chmod 0440 /etc/sudoers.d/$USER

# 2. 安裝 git 和編譯工具
sudo apt update && sudo apt install -y git build-essential curl

# 3. 安裝 Homebrew（版本管理工具如 JDK、Python、Go 透過 brew 安裝）
/bin/bash -c "$(curl -fsSL https://raw.githubusercontent.com/Homebrew/install/HEAD/install.sh)"
# 依照 brew 的提示將 brew 加入 PATH

# 4. 安裝 chezmoi
brew install chezmoi
# 或使用官方腳本
sh -c "$(curl -fsLS get.chezmoi.io)"
```

---

## 初始化

依機器情況選擇以下其中一種方式：

### 情境 A：機器上已有此 repo（最常見）

```bash
# 告訴 chezmoi 使用現有 repo，不克隆新的
chezmoi init --source /path/to/your/dotfiles

# 查看會有哪些變更
chezmoi diff

# 套用設定
chezmoi apply
```

### 情境 B：全新機器，克隆到指定位置

```bash
# 克隆到你偏好的路徑，同時初始化
mkdir -p ~/github
chezmoi init --source ~/github/dotfiles git@github.com:idontwannarock/dotfiles.git

# 查看會有哪些變更
chezmoi diff

# 套用設定
chezmoi apply
```

### 情境 C：全新機器，使用 chezmoi 預設位置

```bash
# chezmoi 會克隆到 ~/.local/share/chezmoi（macOS/Linux）
# 或 %USERPROFILE%/AppData/Local/chezmoi（Windows）
chezmoi init --apply git@github.com:idontwannarock/dotfiles.git
```

> **首次 apply 前**：建議先執行 `chezmoi diff` 確認哪些現有設定會被覆蓋。

---

## 日常操作

```bash
# 拉取最新變更並套用（最常用，已預設 --init --force --refresh-externals）
chezmoi update

# 只看差異，不套用
chezmoi diff

# 套用全部
chezmoi apply

# 只套用特定檔案
chezmoi apply ~/.config/starship.toml

# 進入 source 目錄（編輯設定、commit、push）
chezmoi cd
git add .
git commit -m "..."
git push
exit  # 回到原本的目錄
```

### 開機自動提示

每天開啟第一個 shell（bash/zsh/PowerShell）時，若 dotfiles 有新版本會自動提示：

```
dotfiles: 3 new commit(s). Run 'chezmoi update' to apply.
```

不會自動套用，保留你決定何時更新的控制權。

---

## Troubleshooting

### Windows：`chezmoi update` 報 `%1 is not a valid Win32 application`

症狀：

```
chezmoi: .claude/settings.json.sh: fork/exec ...\*.settings.json.sh: %1 is not a valid Win32 application.
```

原因：chezmoi 本機 config（`~/.config/chezmoi/chezmoi.toml`）缺少 `[interpreters.sh]`
區塊，Windows 無法直接執行 `.sh` script。這個區塊定義在 `.chezmoi.toml.tmpl`，
在本機 config 不存在或過舊時需要 `chezmoi init` 才會 render 進去。

自動修復：`run_onchange_before_patch-chezmoi-config.ps1.tmpl` 會在 `chezmoi apply`
早期偵測並補上 `[interpreters.sh]`，使用者只需要**再跑一次** `chezmoi update`
即可（第一次 apply 會修好 config 但同一 run 的 `.sh` script 可能還在用
舊快取，第二次就會乾淨跑完）。

手動修復：直接執行 `chezmoi init`，這會重新 render `.chezmoi.toml.tmpl`
成本機 config（不會動 source directory、也不會問問題）。

### 任何平台：apply 中止會讓字典序在後的 target 靜默落空

chezmoi 依 **target path 字典序**處理 target，而且**沒有 skip-on-error**。任何一項失敗，
排在它之後的 target 全部不會部署 —— 而 apply 的輸出只有那一行錯誤，不會說「還有 N 項
未處理」。曾因此讓 `Documents/_shared-profile.d/26-glab.ps1` 長期沒部署到 Windows，
正向測試完全看不出來，最後靠跨機比對才發現。

判斷方式：懷疑某個變更沒到某台機器時，先看它的 target path 排在失敗項之前還之後
（`.claude` < `.codex` < `.local` < `Documents`）。`chezmoi status` 會列出所有待處理項目。

防呆：`chezmoi apply` / `chezmoi update` 非零退出時，shell wrapper 會印出警告與待處理
筆數（`Documents/_shared-profile.d/96-chezmoi-guard.ps1` 與
`.chezmoitemplates/shell-common/base` 的 `chezmoi()`，兩邊訊息一致）。

### Windows：`.local/opt/jdk-*/...: Access is denied.`

症狀：`chezmoi apply` 在 JDK 升版時中止，例如

```
chezmoi: .local/opt/jdk-17/bin/server/classes.jsa: Access is denied.
```

原因**不是**檔案鎖，也不是 ACL：Temurin 的 zip 對少數 entry 帶唯讀權限位，chezmoi 解壓
external archive 時把它映射成 Windows 的 `ReadOnly` 檔案屬性，下次升版就無法覆寫自己
寫出來的檔案。chezmoi 不會為了自己的寫入而暫時解除唯讀（[twpayne/chezmoi#3441](https://github.com/twpayne/chezmoi/issues/3441)）。

現況：這個錯誤不會再出現。JDK 與 go 改由 `run_install-00-opt-archives.ps1.tmpl` 安裝：
URL 變動才重裝，並以 `Remove-Item -Force` 刪掉整個目錄再重建，chezmoi 不再寫入
`~/.local/opt/jdk-*`。原本的 `run_onchange_before_clear-readonly-externals.ps1.tmpl`
已在 #184 刪除。強制重裝的指令寫在 `run_install-00-opt-archives.ps1.tmpl` 開頭的註解。

---

## 管理範圍

### 由 chezmoi 管理（chezmoi apply 時自動部署）

| 設定 | 部署目標 | 平台 |
|------|----------|------|
| Shell prompt（[Starship](docs/starship.md)） | `~/.config/starship.toml` | 跨平台 |
| [Vim](docs/vim.md) / IdeaVim | `~/.vimrc`, `~/.ideavimrc`, `~/.vim/` | 跨平台 |
| Bash | `~/.bashrc`, `~/.shell_common` | Windows (Git Bash)、Linux/WSL |
| Zsh | `~/.zshrc`, `~/.shell_common` | macOS |
| PowerShell 7 | `~/Documents/PowerShell/` | Windows |
| PowerShell 5 | `~/Documents/WindowsPowerShell/` | Windows |
| PS shared fragments | `~/Documents/_shared-profile.d/` | Windows |
| Claude Code 全域設定 | `~/.claude/CLAUDE.md` | 跨平台 |
| Claude Code commands | `~/.claude/commands/` | 跨平台 |
| Claude Code agents | `~/.claude/agents/` | 跨平台 |
| Codex CLI 全域設定 | `~/.codex/config.toml` | 跨平台 |
| Codex CLI skills | `~/.codex/skills/` | 跨平台 |
| Statusline binary | `~/.local/bin/statusline` | 跨平台（自動下載） |

### 自動安裝的工具

`chezmoi apply` 時會自動安裝以下工具（若尚未安裝）。各平台的來源已不相同：

| 平台 | 來源 |
|------|------|
| Windows | **`.chezmoiexternal.toml`**（GitHub Releases / 官方 CDN → `~/.local/bin`、`~/.local/opt`）。Scoop 已全面退場，安裝腳本不再呼叫它 |
| macOS | brew；JVM 工具鏈用 sdkman、Python 用 uv |
| Linux/WSL | 一般工具用 apt；JVM 工具鏈用 sdkman、Python 用 uv；Go 用官方 tarball 裝到 `~/.local/go`（apt 版太舊不支援 GOTOOLCHAIN） |

> Scoop 在本 repo 只剩兩個角色：使用者手動執行的 `scoopupdate`，以及維護於外部 gist 的 GUI app 清單。**沒有任何安裝腳本依賴它**。

**基礎設施（before phase）：**

| 工具 | 說明 |
|------|------|
| jq | modify_ scripts 的 JSON 處理 |

**開發語言 / Runtime（install-01-runtimes）：**

Windows 端沒有對應的安裝腳本——整條 toolchain 都由 `.chezmoiexternal.toml` 提供，來源見下表。

| 工具 | Unix 來源 | Windows 來源 |
|------|-----------|--------------|
| NVM + Node.js | 官方 curl installer | external（nvm-windows zip → `~/.local/opt/nvm`）+ `run_once_install-01-nvm.ps1.tmpl` |
| Vim | apt / brew | external → `~/.local/opt/vim` + `dot_local/bin/*.cmd` wrappers |
| Go | Linux 官方 tarball → `~/.local/go`；macOS brew | external（go.dev zip）→ `~/.local/opt/go` |
| Python | uv（3.13） | uv（3.11 + 3.13），由 `run_once_after_migrate-scoop-wave10-toolchain.ps1.tmpl` 觸發 |
| uv | 官方 installer | external |
| Rustup | 官方 rustup-init | 官方 rustup-init（`run_once_after_migrate-scoop-wave10-toolchain.ps1.tmpl`） |
| Maven 3 | sdkman | external → `~/.local/opt/maven` |
| Temurin JDK 8, 11, 17, 21, 25 | sdkman | `run_install-00-opt-archives.ps1.tmpl` → `~/.local/opt/jdk-N` + `java{8,11,17,21,25}.cmd` |
| Starship | Linux external（與 Windows 共用版本）；macOS brew | external |

Go 的 base version ≥ 1.24（支援 GOTOOLCHAIN 自動下載專案需求版本）。Rustup 安裝後，每次 `chezmoi apply` 由 `run_update-rust-toolchain` 自動 `rustup update stable` 追蹤最新版。

**npm 全域工具（install-02-npm-tools）：**

| 工具 | 說明 |
|------|------|
| OpenSpec | 結構化開發流程（`@fission-ai/openspec`） |

**Claude Code CLI（install-02-claude-cli）：** 用 Anthropic 官方 native installer 安裝，不用 npm。只在沒裝時安裝；之後由 Claude Code 自己在背景更新。舊的 npm 版由 install-02-npm-tools 移除，`/status` 才不會出現「Leftover npm global installation」警告。

**Codex CLI（install-04-codex-cli）：** 用 OpenAI 官方 installer 安裝，不用 npm。每次 apply 升到最新版，並把背景 daemon 釘在同一個版本。細節見 [docs/codex-cli.md](docs/codex-cli.md#安裝)。

**Claude Code 設定（install-03-claude-config）：**

| 項目 | 說明 |
|------|------|
| slack plugin | Claude Code plugin |
| 清理 marketplace | `obra/superpowers-marketplace` 的三個 plugin（superpowers、episodic-memory、elements-of-style）全數退役後，連同 cache 目錄一併移除註冊 |
| 清理 | 取消安裝已退役的 plugin／MCP server／npm 工具並清掉殘留 cache，使移除在每台機器上收斂 |

**容器 / 雲（install-containers）：**

Windows 端沒有對應的安裝腳本：docker / kubectl / kubelogin 由 external 提供。Docker 引擎在 WSL2，Windows 只有 CLI（`DOCKER_HOST=tcp://127.0.0.1:2375`）。Lens 與 lazydocker 不納管。

| 工具 | Unix 來源 |
|------|-----------|
| Docker, Docker Compose | apt / brew |
| kubectl, kubelogin | apt / brew（Windows 走 external） |
| Lens | 不納管（手動安裝） |

**CLI 工具（install-cli-tools）：**

Windows 端只裝 twg：其他舊有套件現在不是來自 external、就是來自 OS 內建，或不再納管。

| 工具 | Unix 來源 |
|------|-----------|
| twg（Atlassian Teamwork Graph CLI） | 官方 installer → `~/.local/bin`（三個 OS 都裝；取代 Atlassian MCP，登入要自己跑 `twg login`，見 [docs/claude-mcp.md](docs/claude-mcp.md)） |
| 一般 CLI 工具 | brew（macOS）/ apt（Linux） |
| libpq（psql） | brew，keg-only 故 force-link |
| golangci-lint | 官方 installer → `~/.local/bin`（不在 apt） |
| Hugo | apt，缺套件時退回官方安裝指引 |
| nexttrace | 官方腳本（不在 apt） |
| yt-dlp | apt，缺套件時退回 pip 指引 |

**字型（install-fonts）：**

| 字型 | 說明 |
|------|------|
| CaskaydiaCove Nerd Font Mono | Terminal 字型 |
| JetBrains Mono | 程式字型 |

來源依平台不同：macOS 走 brew cask；Windows 由 external 下載、`run_once_register-fonts` 註冊；原生 Linux desktop 由同一組 external 下載，再由 `run_onchange_after_configure-ptyxis-font` 重建快取並設定 Ptyxis（見 [Linux desktop 終端機字型](docs/linux-terminal-font.md)）；WSL 的字型由主機端終端機負責，不在此管理。

### 不納入 chezmoi（手動管理）

| 項目 | 原因 |
|------|------|
| [SSH keys 與 `~/.ssh/config`](docs/ssh.md) | 每台機器獨立，不應同步；config 含內網 IP 與主機別名。可共用的部分走 `~/.ssh/config.d/` drop-in |
| [Git 憑證](docs/git-credentials.md) | 包含機器專屬 access token |
| GUI 應用程式 | 各機器需求不同（清單維護於 [gist](https://gist.github.com/idontwannarock/cef42b856b878e718a2e402eb8e5d7e1)） |
| NeoVim | 已棄用並自 repo 移除，改用 [Vim](docs/vim.md) 設定；舊設定可自 git history 取回 |

---

## 目錄結構

chezmoi 的 source state 全部收在 `home/` 底下，由 repo root 的 `.chezmoiroot`
（內容為 `home`）指向。repo root 只保留「不部署」的專案基礎建設（CI 原始碼、文件、
測試、OpenSpec），讓根目錄保持精簡。兩者互不干擾：root 的檔案 chezmoi 根本看不到，
因此不需要再用 `.chezmoiignore` 排除。

```
dotfiles/
├── .chezmoiroot              # 內容為 "home"：chezmoi 從 home/ 讀取 source state
├── home/                     # ← chezmoi source root（所有受管設定與安裝腳本）
│   ├── .chezmoi.toml.tmpl    # chezmoi 環境偵測設定（WSL detection 等）
│   ├── .chezmoiignore.tmpl   # 依 OS 排除不適用的檔案
│   ├── .chezmoiexternal.toml # 外部資源（statusline / passgen binary）
│   ├── .chezmoiremove        # 退役檔案清單（跨機器清除已部署的舊檔）
│   ├── .chezmoitemplates/    # 平台專用 template 片段
│   │   ├── bashrc/           #   bashrc/{windows,linux}
│   │   ├── scripts/          #   scripts/{load-nvm}（安裝腳本共用片段）
│   │   ├── shell-common/     #   shell-common/{base,windows,linux,darwin}
│   │   └── zshrc/            #   zshrc/{darwin}
│   ├── Documents/            # Windows PowerShell profiles（chezmoi 管理）
│   │   ├── _shared-profile.d/ #   PS5 + PS7 共用 fragments
│   │   ├── PowerShell/       #   PS7 專屬 profile
│   │   └── WindowsPowerShell/ #   PS5 專屬 profile
│   ├── dot_config/           # ~/.config/ 設定（starship 等）
│   ├── dot_claude/           # ~/.claude/ 設定（commands / skills / output-styles / exact_agents）
│   ├── dot_codex/            # ~/.codex/ 設定（skills）
│   ├── dot_local/bin/        # ~/.local/bin/ 腳本（wrapper 與手動執行的輔助腳本）
│   ├── dot_shell_common.tmpl # ~/.shell_common 入口（依 OS 載入 template 片段）
│   ├── dot_bashrc.tmpl       # ~/.bashrc 入口（Windows Git Bash / Linux/WSL）
│   ├── dot_zshrc.tmpl        # ~/.zshrc 入口（macOS）
│   ├── dot_vimrc / dot_ideavimrc / dot_vim/  # Vim / IdeaVim
│   ├── run_onchange_before_*.tmpl # 前置腳本（jq 安裝、chezmoi config 修復）
│   ├── run_once_install-*.tmpl    # 工具安裝腳本（01-runtimes → 02-claude-cli → 02-npm-tools → 03-claude-config, containers, cli-tools, fonts）
│   ├── run_onchange_*.tmpl        # 設定更新腳本（變更時重跑）
│   └── run_after_*.tmpl           # 後置腳本（Windows codex config 合併）
│
├── .github/workflows/        # GitHub Actions（工具編譯發佈、PR 階段建置檢查、Pester 測試、shell 測試、template render、externals 驗證）
├── tools/                    # 自建工具原始碼（CI 編譯為 release，經 external 拉回，不部署）
│   ├── statusline/           #   Go：Claude Code 狀態列
│   └── passgen/              #   Rust：密碼產生器
├── docs/                     # 工具設定說明文件
├── context/                  # 專案 context（做需求分析時的長青背景，非自動載入）
├── tests/                    # Pester 測試（CI 於 windows-latest 執行）
└── openspec/                 # OpenSpec 變更追蹤
```

需求分析或架構判斷前，先讀 [`context/`](context/index.md)：專案解決什麼問題、domain 詞彙表、反覆適用的原則與約束。它不會自動載入，需要時主動查閱。

---

## 文件

| 文件 | 說明 |
|------|------|
| [Agent 在 worktree 裡工作](docs/agent-worktree.md) | 三個 agent 各自怎麼把 session 搬進 worktree，以及誰搬不了 |
| [Bash](docs/bash.md) | Bash 設定、worklogs、Windows Terminal 整合 |
| [Claude agents 目錄](docs/claude-agents.md) | `exact_agents/` 的維護規則，以及為什麼只留一個 agent |
| [Claude Code](docs/claude-code.md) | Claude Code 設定、plugins、目錄結構 |
| [Claude Code：UI 偏好](docs/claude-ui-preferences.md) | `modify_settings.json.sh.tmpl` 寫入的 UI 設定的理由，以及同步不到的項目 |
| [Claude Code：MCP server](docs/claude-mcp.md) | MCP 成本、scope，哪些 server 不放 user scope |
| [Claude Code：模型與 effort](docs/claude-model-effort.md) | 主 session、subagent、advisor 的模型分工，effort 的全域與 repo 設定 |
| [Claude Code：context 用量](docs/claude-context-budget.md) | Skill description 預算與 system prompt 佔用的量測與精簡 |
| [Claude Code：handoff 與 memory](docs/claude-handoff-memory.md) | `handoff`／`pickup` 的組件與資料流、`MEMORY.md` 索引提醒 |
| [Claude Code：review 流程](docs/claude-review.md) | `code:review-*` 與 `/code:review-architecture` 的檔案方位與實跑經驗 |
| [Claude Code：Status Line](docs/claude-statusline.md) | 自訂狀態列的顯示、依賴、安裝與資料來源 |
| [Codex CLI](docs/codex-cli.md) | Codex CLI 設定、skills、Claude workflow 對齊 |
| [Git 憑證管理](docs/git-credentials.md) | Git 遠端認證（GCM、SSH、WSL） |
| [Windows 上的 Git PATH](docs/git-windows-path.md) | 為何 Machine PATH 要手動插一條，以及 Git 更新後要驗什麼 |
| [herdr](docs/herdr.md) | Agent 多工器的實測行為與陷阱（已在 WSL2 與 Windows 原生驗證） |
| [PowerShell](docs/powershell.md) | PowerShell profile 設定與依賴 |
| [Private workspaces](docs/private-workspaces.md) | 不公開的設定放在獨立 private repo，每台機器選要裝哪些 |
| [Renovate](docs/renovate.md) | external 工具版本自動追蹤與 auto-merge |
| [SSH](docs/ssh.md) | SSH key 設定教學、`~/.ssh/config.d/` Include 慣例 |
| [Windows SSH 與 junction](docs/windows-ssh-junction.md) | SSH session 走不進 junction 的根因，工具選型的第一道篩子 |
| [Starship](docs/starship.md) | Starship prompt 設定 |
| [終端機剪貼簿快捷鍵](docs/terminal-clipboard.md) | Windows Terminal 與 Ghostex 的複製貼上設定、實測結果與回復方式 |
| [Linux desktop 終端機字型](docs/linux-terminal-font.md) | 原生 Linux 的 Nerd Font 與 Ptyxis 設定、重啟 Ptyxis 的步驟、失敗路徑 |
| [User Scripts](docs/user-scripts.md) | 手動執行與 hook 呼叫的輔助腳本（scoop 更新、pwsh 換裝、SDKMAN 更新、影片存檔轉逐字稿、`.env` 備份還原、跨模型 review 用的 agent 多工器 adapter） |
| [Vim](docs/vim.md) | Vim / IdeaVim 設定與快捷鍵 |
| [開機後在背景啟動 WSL](docs/wsl-background-start.md) | 排程工作怎麼設，Ghostex 才連得到 WSL（不由 chezmoi 管理） |
