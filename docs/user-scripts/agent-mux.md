# `agent-mux` 設計備忘

`review-cross-model` 要在另一個終端開一個不同 kind 的 agent。以前它直接下 herdr 指令，
所以在 Ghostex 裡每次都退化。現在 skill 只呼叫 `agent-mux`，兩個多工器的差異都在腳本裡。

動詞、輸出與 exit code 見 `agent-mux --help`。偵測為什麼要跑真指令、`attention` 的兩個意思、
`providerSessionState` 落後、`exit` 為什麼先送 Escape、`jtest` 為什麼存在，寫在腳本註解裡：
`home/dot_local/bin/executable_agent-mux`。

## Ghostex 的對應做法

Ghostex 沒有 split pane，也沒有 `--wait`。對應方式：

- **終端**：在 repo 所屬的 Ghostex project 開一個新 session。repo 是 linked worktree 時，
  用 git common directory 找到它的 project，session 的 cwd 設成 worktree。找不到 project 時
  `start` 直接失敗，不呼叫 `add-project`，因為那會改到 sidebar。
- **啟動參數**：`create-agent` 不收任意參數，所以改用
  `create-session --input "exec <command> <參數>" --start`。`<command>` 取自
  `ghostex agents types`。Ghostex 照樣認得出裡面的 agent（`agentId` 會變成 `codex`）。
- **等待**：每 2 秒輪詢。看到 `working` 之後的第一個非 `working` 狀態就算收斂；送出 10 秒
  後還沒看到 `working`，第一個非 `working` 狀態也算。

## 踩過的坑

- **Codex 的更新提示會吃掉 Enter。** 有新版時，codex 啟動會先跳更新提示。這時 Ghostex
  回報 `idle`，`agents send` 會被拒（訊息寫 `Answer it in chat before sending`），
  所以 `prompt` 回 `blocked`。`/exit` 加 Enter 會選中「Update now」；驗證時真的發生一次，
  codex 從 0.164.0 升到 0.165.0。herdr 把這種對話框回報成 `done` 或 `idle`。
- **查詢失敗不等於 agent 不在了。** gxserver 短暫沒回應時，`alive` 回 `unknown`，
  `prompt` 回 `failed`，`exit` 不送任何按鍵。只有查詢成功、且清單裡沒有它，才算 `gone`。

## 驗證紀錄（2026-10-28，WSL2）

兩個後端都用 `codex`（`--sandbox workspace-write --ask-for-approval never`）跑完整一輪：
`detect` → `start` → `prompt`（要它寫一個檔，檔案內容確認）→ `exit` → `alive` 回 `gone`
→ 對已退出的 agent `prompt` 回 `gone` 且沒有送字 → `close` → 確認清單裡沒有它。
另外各跑一次 `--sandbox read-only --ask-for-approval on-request`，`prompt` 回 `blocked`。

| 後端 | 版本 | 環境 |
|------|------|------|
| herdr | 0.9.5 | 獨立的 named session（`herdr --session <名字> server`），用完刪掉，不碰預設 session |
| Ghostex | 10.31.0 | WSL backend，dotfiles project |

Windows 原生與 macOS 沒有驗證。
