# Claude Code Status Line

自訂狀態列程式的顯示、依賴、安裝與資料來源。從 [claude-code.md](claude-code.md) 搬出，內文不變。

## Status Line

自訂的 Claude Code 狀態列，使用 Go 編寫以獲得更好的效能。

### 顯示效果

```
💛 Opus │ ● high │ ●●●●○○○○○○ 44% 88k/200k │ ⏳ 5h: 24% ⟳ 3h11m │ 7d: 41% ⟳ 2d4h │ dotfiles main* +2 -43
```

單行輸出，由 `│` 分段。段落順序由「多久看一次」決定：session 層級的狀態（模型、effort、額度）在前，隨時在變的工作區狀態在後。

| 段 | 內容 |
|---|---|
| 模型 | emoji + 名稱（💛 Opus / 💠 Sonnet / 🌸 Haiku） |
| Effort | 等級徽章，`ultracode` 為獨立的 ⚡ 徽章 |
| Context | 進度條、百分比、`已用/上限` token 數（上限取 stdin JSON 的 `context_window.context_window_size`） |
| Rate limits | ⏳ 5h／7d 使用率與重置倒數（僅 Pro／Max，且首次 API 回應之後才有） |
| 位置 | 專案目錄名、git 分支（worktree session 前綴 🌿，未提交變更加 `*`）、與 upstream 的差距 `↑N ↓N`（比對上次 fetch 的結果，statusline 本身不 fetch；沒有 upstream 則不顯示）、`+N -N` diff 統計。分支取當前目錄，子目錄亦適用 |

沒有資料的段落整段省略，不留空的 `│`。

### 與 Ghostex 共存

Ghostex 安裝 Claude Code hooks 時，會改 `settings.json` 的兩個地方：

- `statusLine.command` 外面包一層 `agent-statusline.sh`。它仍會執行我們的 `statusline`，畫面不變，Ghostex 從中讀取狀態。
- `hooks.UserPromptSubmit` 加一筆 `agent-shell-notify.sh`。

`modify_settings.json.sh.tmpl` 保留這兩個改動：

- `statusLine.command` 已包含我們的 statusline 路徑 → 保留不動。不包含 → 改回我們的 statusline。
- `UserPromptSubmit` 只管理含 `memory-index-reminder`（與已退役的 `handoff-reminder`）的那一筆，其他 entries 保留。

Ghostex 移除 hooks 時會自己還原 statusLine，下次 apply 也不會留下殘骸。

**2026-09-03 移除**：session id、使用時間、session 花費。三者都拿掉之後第二行只剩 rate limits，於是併回單行。同時移除 stdin 的 `cost` 欄位解析、`formatDuration()` 與 `cWhite`。舊版另有 Burn Rate／今日花費（ccusage）與 MCP 狀態行，早在 simplify-native-data change 就已退役。

### 依賴

| 依賴 | 用途 | 備註 |
|------|------|------|
| [Bun](https://bun.sh/) | 執行 ccusage | |
| [ccusage](https://github.com/ryoppippi/ccusage) | 費用統計 | 透過 `bunx ccusage` 自動下載執行 |
| [Claude Code](https://claude.com/claude-code) | MCP 狀態檢查 | `claude mcp list` |
| [Go](https://go.dev/) 1.18+ | **僅本地開發 statusline 時需要** | 一般使用不需要，見下方說明 |

### 安裝

> **一般使用不需要手動編譯。** `.chezmoiexternal.toml` 會依平台自動從 `statusline-latest` release
> 下載對應的 binary 到 `~/.local/bin/statusline`，`chezmoi apply` 即完成。以下步驟只在你要改
> `tools/statusline/` 的程式碼、想在本機驗證時才用得到。

#### 1. 安裝依賴（僅本地開發）

**Go：**

```bash
# Ubuntu/Debian —— 注意 apt 版本太舊不支援 GOTOOLCHAIN，
# 本 repo 的安裝腳本改用官方 tarball 裝到 ~/.local/go
sudo apt install -y golang-go

# macOS
brew install go

# Windows —— 由 .chezmoiexternal.toml 提供，安裝到 ~/.local/opt/go，無須手動安裝
```

**Bun（執行 ccusage 用）：**

```bash
# macOS/Linux
curl -fsSL https://bun.sh/install | bash

# Windows (PowerShell)
powershell -c "irm bun.sh/install.ps1 | iex"
```

安裝後重新載入 shell：
```bash
source ~/.bashrc  # 或 source ~/.zshrc
```

**ccusage（費用統計）：**

ccusage 不需要預先安裝，`bunx ccusage` 會自動下載並執行。首次執行會稍慢，之後會使用快取。

#### 2. 複製並編譯

```bash
cd tools/statusline
go build -o ~/.claude/statusline.exe .   # Windows
go build -o ~/.claude/statusline .       # macOS/Linux
```

#### 3. 設定 Claude Code

編輯 `~/.claude/settings.json`，加入 statusLine 設定：

**Windows:**
```json
{
  "statusLine": {
    "type": "command",
    "command": "bash -c '/c/Users/<username>/.claude/statusline.exe'",
    "padding": 0
  }
}
```

> **注意（Windows）**：必須用 `bash -c '...'` 包裝，直接呼叫 `.exe` 時 Claude Code 不會透過 shell 執行，stdin 無法 pipe 進去，導致 statusline 空白。

**macOS/Linux:**
```json
{
  "statusLine": {
    "type": "command",
    "command": "~/.claude/statusline",
    "padding": 0
  }
}
```

#### 4. 重啟 Claude Code

### 資料來源

2026-04-01 重構移除 ccusage CLI、JSONL 掃描與 cache 系統，所有資料改從 Claude Code 注入的 stdin JSON 直接取得（context %、token、session cost、duration、rate limits、worktree）。外部 I/O 僅剩 git 命令與進程計數。

### 平行化與 timeout

主流程用 goroutine 平行跑慢源 + 1 秒 `asyncTimeout`：

- `getGitInfo()` — 內部再分 3 個 goroutine：`git branch --show-current` / `git status --porcelain=v2 --branch`（同一個行程同時給出未提交變更與 ahead/behind）/ `git diff --shortstat`。Wall time = max(spawn) 而非 sum，Windows warm 中位數 428 ms（2026-04-24 平行化前為 1111 ms，常超時導致 branch/diff 段被吞掉）。

未在 1 秒內完成時，對應段落會以空字串呈現（不阻塞 statusline 渲染）。

### Session 追蹤

**Effort 等級** 優先取 stdin JSON 的 `effort.level`（per-session，跟著 `/effort` 即時變動）；欄位不存在時退回環境變數 `CLAUDE_EFFORT`，再退回 `~/.claude/settings.json` 的 `effortLevel` 靜態預設。

**活躍 session 數量** 曾以 `[N]` 徽章顯示，2026-09-03 移除。連同 `count_unix.go`／`count_windows.go` 與 `golang.org/x/sys` 相依一併刪除。

### 參考

樣式參考自 [Claude Code Status Line](https://jackle.pro/articles/claude-code-status-line)
