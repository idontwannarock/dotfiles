## MODIFIED Requirements

### Requirement: 觸發失敗時報錯並退出
`createnewlog` SHALL 在 `gh workflow run`、`gh run list`、或 `gh run watch` 任一步驟失敗時，印出可辨識的錯誤訊息並以非零狀態碼退出（函式 return 非零；PowerShell 以 `[Console]::Error.WriteLine` 印出訊息、設定 `$global:LASTEXITCODE = 1` 後 `return` 表達，不用 `Write-Error`，因其在 caller 設 `$ErrorActionPreference = 'Stop'` 時會變成 terminating error）。`gh run watch` 的非零退出若由 GitHub API 暫時性錯誤造成（run 實際未失敗），SHALL 不算失敗，改為重試。

#### Scenario: gh workflow run 失敗
- **WHEN** `gh workflow run` 返回非零 exit code（例如未登入、repo 不存在）
- **THEN** 函式印出錯誤訊息並立即退出，不繼續後續步驟

#### Scenario: 找不到 run ID
- **WHEN** 輪詢 10 秒後仍無與觸發前記下者不同的 run ID
- **THEN** 函式印出「error: 找不到 workflow run（輪詢 10 秒仍未出現新 run），請到 GitHub Actions 頁面確認」並退出非零

#### Scenario: run watch 失敗
- **WHEN** `gh run watch --exit-status` 返回非零，且 `gh -R idontwannarock/worklogs run view <id> --json status,conclusion` 顯示 `status` 為 `completed`、`conclusion` 不是 `success`（run 失敗或被取消）
- **THEN** 函式以 `gh run watch` 的非零 exit code 退出，錯誤訊息附 run URL `https://github.com/idontwannarock/worklogs/actions/runs/<id>`

#### Scenario: run watch 遇到 GitHub API 暫時性錯誤
- **WHEN** `gh run watch --exit-status` 返回非零，且 `gh run view` 顯示 run 尚未 `completed`，或 `gh run view` 本身失敗（例如 jobs API 回 `HTTP 502`）
- **THEN** 函式等 5 秒後重新執行 `gh run watch`，總共最多 120 次（約 10 分鐘）；120 次後仍無法確認 run 已完成，函式以非零退出，錯誤訊息附 run URL

#### Scenario: run watch 非零但 run 已成功
- **WHEN** `gh run watch --exit-status` 返回非零，但 `gh run view` 顯示 `status` 為 `completed`、`conclusion` 為 `success`
- **THEN** 函式視為成功，印出完成訊息並退出 0
