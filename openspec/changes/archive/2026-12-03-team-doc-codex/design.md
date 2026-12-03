## Context

`confluence-team-doc` 原本是 Claude 專用的一份檔案樹。其他跨工具 skill（例如 `wsl-chrome-cdp`、`chezmoi-author`）已用 shared body 加 name-map wrapper 部署到兩端。這個 change 把 `confluence-team-doc` 套用同一種形狀。

## Decisions

- **Shared body 與 references 的位置。** SKILL 主檔放在 `home/.chezmoitemplates/skills/confluence-team-doc.md`。`workflow.md` 放在 `home/.chezmoitemplates/skills/confluence-team-doc/`，因為它含工具相依的文字。`doc-taxonomy.md` 與 `page-anatomy.md` 不含工具相依文字，兩端各用一個單行 wrapper 引用同一份檔案。
- **工具名稱用 name-map 表示。** Claude 端的 `AskUserQuestion` 在 Codex 端改為「在對話中提問並等待回覆」。Name-map 字串只在句中替換，Claude 端的輸出保持不變。
- **memory 目錄用 name-map 表示。** 同一條慣例（`<memoryDir>/<repo-slug>/`）在兩端都成立，`pickup` 與 `handoff` 已用 `{{ .n.memoryDir }}` 表示。這個 skill 的 `memDir` 在 Claude 端寫成「the project memory directory」，在 Codex 端寫成 `~/.codex/memories/<repo-slug>/`，所以 Claude 端的句子不變。
- **只有 `MEMORY.md` 索引是 Claude 端獨有的。** `docs/claude-code.md` 記載 Codex 沒有 `MEMORY.md` 也沒有索引 hook。步驟 8 的「寫入 `MEMORY.md` 索引行」只留在 Claude 分支；Codex 分支不寫索引行。Codex 端的步驟 1 仍會讀取目錄內所有 `reference-*.md` 與 `feedback-*.md`，所以後續 agent 找得到。
- **條件分支只看讀者。** `{{ if eq .n.tool "claude" }}` 只用在步驟 8 的兩段文字，前面有 `axis: reader` 標記，符合 `tests/skill-name-map-axis.test.sh` 的規則。
- **`.local/` 守衛兩端都排除。** `space.md` 含機器本地座標，兩端的目標路徑都列入 `.chezmoiignore.tmpl`。Codex 端的 `$confluence-team-doc` 提及寫法與 `dev-workflow` 其他 skill 一致。

## Risks

- Codex 端寫入 `~/.codex/memories/<repo-slug>/` 是沿用 `pickup`、`handoff` 的慣例，本次沒有在 Codex 端實際跑過步驟 1 與步驟 8。
- Codex 端的 `twg` 指令是否繼承 `TWG_COMMAND_SURFACE_RESTRICTION=basic-v1` 未驗證。該變數設在 `shell-common/base` 與 Claude 的 `settings.json` env；Codex 的 shell 是否載入它，取決於 Codex 啟動方式。此 skill 只用 `basic` 層級指令，所以不依賴該變數。
- `twg` CLI 在 Codex sandbox 內是否可用，本次未驗證。
