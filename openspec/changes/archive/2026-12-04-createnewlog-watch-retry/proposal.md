## Why

2026-12-04 的兩次 `createnewlog` 都遇到 GitHub 收尾延遲：run `47238274818` 的 log 在 00:44:17 結束，GitHub 到 00:49:07 才把 job 標成 completed，期間 jobs API 回 `HTTP 502`，`gh run watch` 因此非零退出，`createnewlog` 回報失敗。實際上 workflow 成功。目前 `gh run watch` 的非零退出碼無法區分「run 失敗」與「GitHub API 暫時出錯」。

## What Changes

- `gh run watch` 非零退出時，`createnewlog` 以 `gh run view <id> --json status,conclusion` 判斷 run 實際狀態：
  - `completed` 且 `success`：視為成功。
  - `completed` 且非 `success`：視為失敗，退出碼與現行相同。
  - 未 `completed`，或 `gh run view` 本身失敗：等 5 秒後重新 `gh run watch`，最多 120 次（約 10 分鐘），仍不行才失敗。
- 失敗訊息附 run URL `https://github.com/idontwannarock/worklogs/actions/runs/<id>`。
- PowerShell（`10-aliases.ps1`）與 POSIX（`shell-common/base`）兩版同步修改。

## Capabilities

### New Capabilities

無。

### Modified Capabilities

- `worklog-workflow-trigger`：修改 Requirement「觸發失敗時報錯並退出」的 Scenario「run watch 失敗」，新增暫時性 API 錯誤的重試與 run URL。

## Impact

- `home/Documents/exact__shared-profile.d/10-aliases.ps1`：`createnewlog` 函式。
- `home/.chezmoitemplates/shell-common/base`：`createnewlog` 函式。
- `openspec/specs/worklog-workflow-trigger/spec.md`：經 delta spec 更新。
- 觸發 workflow 與取得 run ID 的流程不變。
