# Claude Code 的 handoff 與 memory 機制

`handoff`／`pickup` 的組件與資料流，以及 `MEMORY.md` 索引提醒 hook。從 [claude-code.md](claude-code.md) 搬出，內文不變。

## Handoff 機制

切換 session 時的無縫接續機制。由 skill、hook、statusline 三者配合：

### 組件

| 角色 | 檔案 | 觸發 |
|---|---|---|
| Command / Skill | `dot_claude/commands/handoff.md.tmpl`＋ `dot_codex/skills/handoff/`；共用 body 在 `.chezmoitemplates/skills/handoff.md` | `/handoff`、「切 session」、reminder 後確認 |
| 復原端 | `dot_claude/commands/pickup.md.tmpl` ＋ `dot_codex/skills/pickup/`；共用 body 在 `.chezmoitemplates/skills/pickup.md` | `/pickup <id>`；無參數則取最新一份 |
| 提醒 hook | `dot_claude/hooks/executable_handoff-reminder.sh` | UserPromptSubmit；context 達 40/70/90% 各提醒一次 |
| Cache writer | `tools/statusline/statusline.go` 的 `writeContextWindowCache()` | 每次 statusline 渲染 |
| 註冊 | `dot_claude/modify_settings.json.sh.tmpl` jq patch | chezmoi apply 時生效 |

### 資料流

Statusline 每次渲染寫兩份 cache（`context_window_size > 0` 時）：

- `~/.cache/claude-handoff/session-<id>.cache` — 精確匹配當前 session
- `~/.cache/claude-handoff/latest.cache` — 跨 session fallback，永不清理

Reminder hook 解析當前 context 使用率的順序：

1. `$CLAUDE_HANDOFF_CONTEXT_WINDOW` env var（debug/override 專用）
2. `session-<id>.cache`（主要）
3. `latest.cache`（跨 session fallback）
4. Model name mapping → 200000
5. Default 200000

`latest.cache` 存在的原因：新 session 的首個 prompt 在 statusline 首次重繪前就進來時，`session-<id>.cache` 尚未寫出，靠它避免誤觸發 200k fallback。

Per-session 的 `session-<id>.cache` / `reminded-*` 哨兵刻意**不清理**：檔案僅 7B、以 session-id 命名永不撞號，留著無害；過去的 SessionEnd 清理 hook 因 SessionEnd 觸發不可靠（terminal 直接關、crash 都不跑）本就會洩漏，已移除。

### 產出與共用約定

`/handoff` 的輸出：

- `~/.agent/handoffs/<repo-slug>/<YYYY-MM-DD-HHMM>__<slug>.md` — 簡短 checkpoint（≤50 行，以 references 為主，不重述既有 artifact）
- 印出該檔絕對路徑，以及可直接複製的 `/pickup <id> in <語言>` 指令（英文 session 不加後綴）

落點在 `~/.agent/` 而非 repo 內或工具專屬 dotdir。副作用是不需要動 `.gitignore` — 檔案本來就不在 repo 裡。

`repo-slug` 的算法見 [session-handoff spec](../openspec/specs/session-handoff/spec.md)，與 `~/.agent/memory/<id>/` 的 auto-memory 規則同源。不用 `--show-toplevel`：它在 linked worktree 裡會依 worktree 分裂成多個目錄，彼此看不見。

這個目錄不只放 session state：`/code:review-architecture` 的體檢報告也寫在這裡，靠同一套 `pickup` 契約被接手（見下節）。

### 待辦清單與封存

這個目錄同時當待辦清單用：`/handoff-list` 列出未封存項，`/pickup` 在 `## Next steps` 全數達成後經使用者確認才把檔案 `mv` 進 `<repo-slug>/archive/`。規則見 [session-handoff spec](../openspec/specs/session-handoff/spec.md) 的「pickup 完成後提議封存」與「handoff-list 只列與標註」。舊的 `~/.local/state/handoffs/<repo-slug>/` 與 `<repo>/.claude/handoffs/` 仍會被 `pickup` 回退查找；新產出一律寫 `~/.agent/handoffs/`。

刻意不與 `finish-branch` 耦合：跨 repo 交接與 `code:review-architecture` 報告不對應任何分支，綁在一起會讓它們永遠無法封存。

### 設定需求

- `jq` 必須安裝（hooks 依賴）
- `CLAUDE_HANDOFF_CONTEXT_WINDOW` env var **不要**放進 settings.json — 會破壞 cache-first 的動態性（每次都走 env 就不會讀 cache）

## Auto-memory 索引提醒

每個 repo 的 auto-memory 住在 `~/.agent/memory/<repo-slug>/`，目錄裡的 `MEMORY.md` 是索引，**每個 session 開場全量載入**。超過約 24KB 之後尾端條目不再載入，而「沒載入」與「沒這回事」在讀者那邊輸出完全相同 —— 沒有任何東西會報錯。

### 組件

| 角色 | 檔案 | 觸發 |
|---|---|---|
| 目錄解析 | `dot_local/bin/executable_claude-memory-seed`（`where` 子命令） | 與寫 `autoMemoryDirectory` 同一支，兩者不可能對不上 |
| 提醒 hook | `dot_claude/hooks/executable_memory-index-reminder.sh` | UserPromptSubmit；`MEMORY.md` 達 16／24／30KB 各提醒一次 |
| 整理準則 | `.chezmoitemplates/user-system-prompt.md` §5 | 只給 Claude；Codex 沒有 `MEMORY.md` 也沒有這支 hook |
| 註冊 | `dot_claude/modify_settings.json.sh.tmpl` jq patch | chezmoi apply 時生效 |

### 為什麼門檻是位元組不是行數

載入上限是位元組預算。一個 repo 可以有 150 條一句話的 hook，另一個只有 40 條但每條都是段落 —— 行數對兩者給不出同一個答案。

### 兩個實作上的坑

- `claude-memory-seed where` 印的是**字面的 `~`**。bash 不展開變數裡的 tilde，不手動展開的話 `-f` 測試必然為假，hook 會完全靜默地永遠不觸發。
- sentinel 綁 `(session_id, tier)`，與 `handoff-reminder` 共用 `~/.cache/claude-handoff/`。同一個 session 跨越同一階只講一次。
