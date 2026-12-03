## Why

十個 spec 與程式碼或 skill 不一致（audit 7 的第一、三節）。每條說法都先對照來源檔複核；成立的才改，不成立的略過。

## What Changes

- `claude-memory-seed`：刪除 `jq` 缺席時印 stderr 的說法（實際為安靜 no-op），刪除「目標非空時印警告」（實際不印）。
- `agent-reference-layout`：finish-branch 指標的敘述改為只在共用 body 維護一份；wrapper 的 `description` 另含同一路徑。
- `claude-config`：退役清單由 11 列補到 16 列，與 `run_onchange_install-03-claude-config.ps1.tmpl` 一致。
- `cross-model-review`：repo 唯讀改寫為「偵測而非預防」。`home/dot_agent/reference/cross-model-counterparts.md` 第 17、19 行同步修正。
- `wsl-chrome-browser-session`：改為重用執行中的 Chrome，否則以獨立 profile 啟動；只停止任務自己啟動的 Chrome；失敗情況的區分縮為實際區分的兩類。WSLg 與日期觀察段搬到 `references/wsl.md`（來源為 `home/.chezmoitemplates/skills/wsl-chrome-cdp/wsl.md`）。
- `discipline-skills`：finish-branch 不讀寫 `active_workflows.md`；列由呼叫它的流程移除，見 `workflow-concurrency`。
- `worklog-workflow-trigger`：PowerShell 改用 `[Console]::Error.WriteLine` 加 `$global:LASTEXITCODE`；run ID 改為觸發前記下、觸發後輪詢 10 秒；找不到 run 的訊息依程式碼改寫。
- `repo-workflow-switching`：觸發措辭改為中英文，英文在 `Use when` 子句內。
- `workflow-instructions`：文件語言改為英文；刪除「review 需修正時建議大小型流程」的 scenario；清理只針對本地分支。
- `workflow-concurrency`：移除「非正典 key 時合併產物並修正 registry」的 scenario（無 skill 步驟實作）。

## Capabilities

### Modified Capabilities

- `claude-memory-seed`：jq 缺席的行為與警告的敘述。
- `agent-reference-layout`：finish-branch 指標的維護位置。
- `claude-config`：退役清單的列數與內容。
- `cross-model-review`：唯讀邊界的敘述。
- `wsl-chrome-browser-session`：profile、teardown、診斷與 reference 的敘述。
- `discipline-skills`：finish-branch 與 `active_workflows` row 的關係。
- `worklog-workflow-trigger`：錯誤回報、run ID 流程與訊息。
- `repo-workflow-switching`：skill description 的觸發措辭。
- `workflow-instructions`：文件語言、review 後的流程建議、分支清理範圍。
- `workflow-concurrency`：registry 的非正典 key 規定。

## Impact

- 只改 spec 的 delta 與兩個 reference/skill 文件的文字。不改任何腳本行為。
- `home/dot_agent/reference/cross-model-counterparts.md` 與 `home/.chezmoitemplates/skills/wsl-chrome-cdp.md`、`home/.chezmoitemplates/skills/wsl-chrome-cdp/wsl.md` 會重新渲染；渲染結果只在 reference 段落有差異。
- 不處理：第二節的程式碼修正（如 `claude-config:205` 的 Continue/Stop 包夾、`agent-reference-layout:49` 的 index 補行）、`okf-bundle-conventions`、`confluence-kb-indexing`，以及 `review-lenses` 相關檔案。
