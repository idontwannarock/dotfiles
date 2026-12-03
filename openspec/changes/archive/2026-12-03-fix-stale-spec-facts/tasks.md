## 1. 修正 spec（delta）

- [x] 1.1 `discipline-skills`：六個 skill 改四個；移除 `verify-done`；`finish-branch` 收尾行為不含 `.bare`
- [x] 1.2 `workflow-instructions`：隔離工作區改依 `dev-workflow-isolation` reference；大型流程驗證步驟；team-doc 退化場景
- [x] 1.3 `agent-reference-layout`：移除 `bare-worktree` 要求與場景
- [x] 1.4 `local-files-store`、`session-handoff`、`claude-memory-seed`：移除 `.bare` 場景
- [x] 1.5 `statusline-native-data`、`statusline-git-diff-stats`：與單行輸出一致
- [x] 1.6 `tool-dependencies`、`template-render-ci`：移除 fastfetch；Claude Code 腳本改現名；註明退役腳本

## 2. 修正文件與註解

- [x] 2.1 `context/glossary.md`、`context/principles.md`
- [x] 2.2 `README.md`（readonly 錯誤的現況、herdr 平台）
- [x] 2.3 `docs/codex-cli.md`、`docs/powershell.md`
- [x] 2.4 `home/.chezmoiignore.tmpl`、`.github/workflows/test-render.yml` 的註解

## 3. 驗證

- [x] 3.1 `openspec validate fix-stale-spec-facts`
- [x] 3.2 archive 後 `openspec validate --all`
- [x] 3.3 grep 確認主 spec 與文件不再把退役事物當現行
