# Claude Code 設定

Claude Code 相關的個人設定檔案。

> 本文件記載操作步驟、故障排除與各能力的檔案方位。跨 change 反覆適用的判斷依據(為什麼這樣設計)在 [`context/`](../context/index.md);可驗收的行為契約在 `openspec/specs/`。

## 目錄結構

```
tools/statusline/           # 自訂狀態列程式
    statusline.go

dot_claude/                 # ~/.claude/ 設定（chezmoi 管理）
├── CLAUDE.md               # 全域指令
├── commands/               # Commands（非 exact_）
│   ├── git/                # Git 操作簡寫指令
│   └── code/               # Code Review 指令
├── skills/                 # 自家 discipline skills（非 exact_）
├── output-styles/          # Output styles（非 exact_）
├── hooks/                  # Hook 腳本
└── exact_agents/           # Agents（exact_：自動清理移除的檔案）——只有 reviewer 一個
```

`commands/`、`skills/` 與 `output-styles/` 刻意**不用** `exact_` 前綴——這幾個目錄天生會有 plugin 寫入的、機器專屬的、或實驗中的檔案（本機實測即有 3 個未受管理的 command）。`exact_agents/` 則是 chezmoi 獨佔，用 `exact_` 才對。

注意 `exact_` 是**單層**語意：`exact_agents/` 只管 `~/.claude/agents/` 的直接子項。底下若加子目錄，子目錄本身也要帶 `exact_`，否則其中被刪除的檔案永遠不會被修剪，而且是靜默的——apply 退出碼 0、`chezmoi diff` 空白、`chezmoi status` 也不列出。

因此退役一個 command/skill/output style 時，必須在 `home/.chezmoiremove` 點名該路徑，移除才會傳播到每台機器。

### Output style（ELI5）同時給 Claude 與 Codex

Output style 的內文只有一份：`home/.chezmoitemplates/output-style.md`。兩個薄 wrapper 取用它：

- Claude：`home/dot_claude/output-styles/ELI5.md.tmpl`，加 frontmatter，內文用 `{{ template }}`。
- Codex：`home/dot_codex/AGENTS.md.tmpl`，接在共用 prompt 後面，標題 `# Output style`。

Codex 沒有 output style 這個檔案類型，所以內文以一般指令的形式進 `AGENTS.md`。約束力是否與 Claude 相同，未確認。

內文含三組可檢查的規則，改寫自 [ste-zht](https://github.com/dualface/ste-zht)（MIT）：寫作規則、10 個狀態詞、固定回報模板。另有兩條自家的規則，不在 ste-zht 裡：「解釋深度隨使用者熟悉度調整」，以及「寫之前先確認讀者與下一步」。後者對應 ISO 24495-1 的讀者與用途原則。此 style 只涵蓋 ASD-STE100 與 ISO 24495-1 的一部分，不得聲稱完全符合：STE 缺核准詞典、名詞串限制、時態限制；ISO 缺「用讀者測試」的流程。

寫作規則適用於所有產出的文字：回覆、commit message、PR/MR 描述、錯誤訊息、docs 與工作對話。這條原本在 `user-system-prompt.md` 的「Prose you produce」，已併入 `output-style.md`。`user-system-prompt.md` 不再有寫作規則，換成別的 output style 時不會與它衝突。

改內文時改 `output-style.md`，不要改 wrapper。不要把這份內文放進 `user-system-prompt.md`：那份同時是 `CLAUDE.md`，Claude 會讀到兩次。

## Global Instructions (CLAUDE.md)

全域指令檔，設定 Claude Code 的預設行為。

### 預設工作流程

安裝後，Claude Code 在收到實作需求時會先詢問是否要使用 **OpenSpec** 流程
（Small / Large / Skip）。流程與紀律全部由自家 cross-tool skills 提供
（chezmoi shared-body + per-tool name-map，Claude / Codex 同一份身體）：

| Skill | 角色 |
|-------|------|
| `dev-workflow` | Orchestrator — 流程選擇、workspace 隔離、OpenSpec 生命週期 |
| `grill` | Large 流程前端 — 一次一題訪談，共識確認前不動工；結論直接進 openspec artifacts |
| `tdd` | 實作紀律 — 只在預先同意的 seam 測試、red before green、垂直切片 |
| `diagnose` | Bug 進入點 — 先建 feedback loop 才准提假設；根因餵進 proposal 的 Why |
| `finish-branch` | 分支收尾 — merge/PR/處置；worktree 的四個靜默陷阱查 `~/.agent/reference/git-worktree-hazards.md` |

瑣碎任務（改 typo、一行修改）會自動跳過詢問。

### 外部 skill：herdr

`herdr` 是目前唯一向上游同步的 skill，由 `run_onchange_install-herdr-skill.sh.tmpl` 從本機 binary 取得。同步機制與設計理由見 [herdr.md](herdr.md)。

### 前置需求

- **OpenSpec CLI**（`@fission-ai/openspec`）：`dev-workflow` 開場執行 `~/.agent/bin/ensure-openspec.sh`，按需安裝 CLI 並初始化專案。一般不需手動執行；行為以腳本為準。

## Plugins

由 `run_onchange_install-03-claude-config` 安裝。目前只有一個：

| 名稱 | 來源 | 說明 |
|------|------|------|
| slack | `claude-plugins-official` | Slack 讀寫、搜尋、Block Kit |

已退役的 plugin 與理由、cache 清理規則見 `openspec/specs/claude-config/spec.md`。清單本身是安裝腳本的 `$retiredPlugins`。退役一個 plugin 就往那張表加一列；只刪安裝那行，已 apply 過的機器不會移除它。

### 更新探針

`run_update-claude-plugins` 先用 `git ls-remote` 探測每個 marketplace，只更新有移動的。邏輯與失敗行為以腳本為準。要強制一次全量刷新，刪掉 `~/.cache/dotfiles/claude-marketplace-shas`。

### Plugin Scope 管理

`enabledPlugins` 支援三個 scope：

| Scope | 檔案位置 | 用途 |
|-------|----------|------|
| User | `~/.claude/settings.json` | 每個 session 都啟用（預設此專案管理的位置） |
| Project | `<repo>/.claude/settings.json` | 只在該 repo 啟用，可 commit 給 team 共享 |
| Local | `<repo>/.claude/settings.local.json` | 只在該 repo 啟用，gitignore 不分享 |

**Plugin 本體只下載一次**到 `~/.claude/plugins/cache/`（user-level），scope 只控制可見性。user-level disable 不會刪除 cache，project-level 啟用時零下載成本。

**什麼時候用 project-level？**
- Plugin 負擔大（例如帶很多 MCP tools 的 plugin），但只在特定專案需要
- Team 共享：希望隊友進 repo 就自動啟用某些 plugin

**在 project 啟用某 plugin 的步驟**

1. 確認該 plugin 已在 user-level marketplace 註冊過（`~/.claude/settings.json` 的 `extraKnownMarketplaces` 有來源）
2. 在專案根目錄建立 `.claude/settings.json`（若沒有）
3. 加入 `enabledPlugins`：
   ```json
   {
     "enabledPlugins": {
       "slack@claude-plugins-official": true
     }
   }
   ```
4. 若要分享給 team：`git add .claude/settings.json`；只自己用：改放 `.claude/settings.local.json`（已在 Claude Code 預設 gitignore）

參考：[Claude Code settings docs](https://code.claude.com/docs/en/settings.md)

### Windows 已知問題：Plugin Hook Error

Windows 上 plugin 的 `.sh` hook 會因路徑反斜線、CRLF、UTF-8 BOM 而失敗。`run_onchange_install-03-claude-config.ps1.tmpl` 在 apply 時修補，行為見該腳本與 `claude-config` spec。

追蹤中的 upstream issue：

- [#21878](https://github.com/anthropics/claude-code/issues/21878)：Hook scripts fail on Windows: backslash paths
- [#22906](https://github.com/anthropics/claude-code/issues/22906)、[#22934](https://github.com/anthropics/claude-code/issues/22934)：SessionStart hook errors cause CLI freeze

官方修復後可移除 workaround。

## 其他專題

| 主題 | 文件 |
|------|------|
| MCP server 的成本與 scope | [claude-mcp.md](claude-mcp.md) |
| 模型分工與 effort 等級 | [claude-model-effort.md](claude-model-effort.md) |
| Skill Listing Budget 與 system prompt 佔用 | [claude-context-budget.md](claude-context-budget.md) |
| `/config` 中被 chezmoi 同步的 UI 偏好 | [claude-ui-preferences.md](claude-ui-preferences.md) |
| Status Line | [claude-statusline.md](claude-statusline.md) |
| Handoff 機制與 Auto-memory 索引提醒 | [claude-handoff-memory.md](claude-handoff-memory.md) |
| Code Review 與 Arch Review | [claude-review.md](claude-review.md) |
