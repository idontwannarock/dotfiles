## 1. Spec 與 reference 文字

- [x] 1.1 `claude-memory-seed`：刪 `jq` 缺席的 stderr 說法與「僅印警告」（`home/dot_local/bin/executable_claude-memory-seed:166,175-180`）
- [x] 1.2 `agent-reference-layout`：finish-branch 指標的維護位置（`home/dot_claude/skills/finish-branch/SKILL.md.tmpl:6` 與 codex 版）
- [x] 1.3 `claude-config`：退役清單補 5 列，理由取自 `run_onchange_install-03-claude-config.ps1.tmpl:59-63`
- [x] 1.4 `cross-model-review`：唯讀改寫為偵測而非預防（`review-cross-model.md:16,83`）
- [x] 1.5 `cross-model-counterparts.md` 第 17、19 行與同檔第 23、76 行對齊
- [x] 1.6 `wsl-chrome-browser-session`：profile、teardown、診斷區分、reference 位置（`wsl-chrome-cdp.md:50-52,118-123`）
- [x] 1.7 WSLg 與日期觀察段搬到 `home/.chezmoitemplates/skills/wsl-chrome-cdp/wsl.md`
- [x] 1.8 `discipline-skills`：finish-branch 不碰 `active_workflows.md`（`finish-branch.md:104-106`、`dev-workflow.md:55`）
- [x] 1.9 `worklog-workflow-trigger`：PowerShell 錯誤寫法、run ID 流程、not-found 訊息（`10-aliases.ps1:7-9,17-58`、`shell-common/base:55-98`）
- [x] 1.10 `repo-workflow-switching`：觸發措辭（`switch-repo-workflow/SKILL.md:3`）
- [x] 1.11 `workflow-instructions`：文件語言改英文（REMOVED + ADDED）、刪大小型建議、清理只限分支（`dev-workflow.md:81,98,102-105`、`user-system-prompt.md`）
- [x] 1.12 `workflow-concurrency`：移除非正典 key 的 scenario（無 skill 步驟實作，`dev-workflow.md:35`）

## 2. 渲染與測試

- [x] 2.1 `chezmoi execute-template` 渲染 Claude 與 Codex 的 wsl-chrome-cdp `SKILL.md.tmpl` 與 `references/wsl.md.tmpl`，皆 exit 0
- [x] 2.2 `sh tests/review-lens-refs.test.sh` 與其他碰到的 `tests/*.test.sh`

## 3. OpenSpec

- [x] 3.1 `openspec validate fix-agent-spec-drift`
- [x] 3.2 `openspec archive -y fix-agent-spec-drift`
- [x] 3.3 `openspec validate --all` 為 0 failed
