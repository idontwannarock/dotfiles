## Why

盤點發現多份 spec 與文件仍描述已退役或已改名的東西。agent 讀到這些內容會照錯的規則做事。

證據都已用 `git log` 或現況檔案核對：

- `.bare` 佈局已於 2026-09-04 退役，`~/.agent/reference/bare-worktree/` 已不存在。
- `verify-done` 與 `worktree` skill 已刪除（#172、#153），`home/.chezmoiremove` 已列名。
- #144（8eadf32）把 statusline 收成一行，並移除 session id、時長、成本與 worktree 名稱。
- `run_once_install-fastfetch.sh.tmpl` 於 b063774 刪除。Claude Code 安裝腳本改名為 `run_install-02-claude-cli.*`。
- `run_onchange_before_clear-readonly-externals.ps1.tmpl` 於 ff5625c 刪除。
- Atlassian MCP 已由 `twg` CLI 取代（#239）。`codex-claude-parity` skill 已移除。

## What Changes

- 修正 spec：移除或改寫已退役事物的要求與場景。行為本身不變。
- 修正文件：`context/glossary.md`、`context/principles.md`、`README.md`、`docs/codex-cli.md`、`docs/powershell.md`。
- 修正註解：`home/.chezmoiignore.tmpl`、`.github/workflows/test-render.yml`。

## Capabilities

### New Capabilities

無。

### Modified Capabilities

- `discipline-skills`：六個 skill 改為四個；移除 `verify-done` 與 `worktree`；`finish-branch` 不再有雙架構要求。
- `workflow-instructions`：隔離工作區的依據改為 `dev-workflow-isolation` reference；大型流程的驗證步驟改名；team-doc 退化場景改以 `confluence-team-doc` skill 為準。
- `agent-reference-layout`：移除 `bare-worktree` 相關要求與場景。
- `local-files-store`、`session-handoff`、`claude-memory-seed`：移除 `.bare` 場景。slug 規則不變。
- `statusline-native-data`、`statusline-git-diff-stats`：改成與單行輸出一致。
- `tool-dependencies`：移除 fastfetch 要求；Claude Code 安裝腳本改用現名。
- `template-render-ci`：註明 `clear-readonly-externals` 腳本已退役。

## Impact

- 只改 spec、文件與註解。不改任何會被 render 或執行的程式。
- 不在範圍：把 `docs/claude-code.md` 拆分、合併重複規則、補缺少的 Purpose。
