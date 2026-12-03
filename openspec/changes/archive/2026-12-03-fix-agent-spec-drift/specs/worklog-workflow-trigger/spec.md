## MODIFIED Requirements

### Requirement: createnewlog 觸發 GitHub workflow 而非本地操作
`createnewlog` SHALL 在 PowerShell 與 POSIX shell（bash/zsh）下皆以**函式**形式定義（不是 alias），行為為觸發遠端 `create-daily.yml` GitHub Actions workflow 並等待其完成，不執行任何本地 git 操作。

#### Scenario: 從任意 CWD 觸發成功
- **WHEN** 使用者在任一目錄（包含非 git repo 的 `~` 或 `/tmp`）執行 `createnewlog`
- **THEN** 函式呼叫 `gh -R idontwannarock/worklogs workflow run create-daily.yml`，成功觸發 workflow 並繼續後續步驟，不會因為 CWD 不是 git repo 而失敗

#### Scenario: 等待 workflow run 完成
- **WHEN** workflow 已觸發
- **THEN** 函式在觸發前先以 `gh -R idontwannarock/worklogs run list --workflow=create-daily.yml --limit=1 --json databaseId --jq '.[0].databaseId'` 記下目前最新的 run ID；觸發後每秒以同一查詢輪詢，最多 10 秒，取第一個與記下者不同的 ID；取得後執行 `gh -R idontwannarock/worklogs run watch <id> --exit-status` 阻塞直到 run 完成

#### Scenario: 完成後不做本地 checkout
- **WHEN** workflow run 成功完成
- **THEN** 函式印出完成訊息後返回；**不執行** `git fetch` / `git checkout` / `git pull` 等本地 git 指令

### Requirement: 觸發失敗時報錯並退出
`createnewlog` SHALL 在 `gh workflow run`、`gh run list`、或 `gh run watch` 任一步驟失敗時，印出可辨識的錯誤訊息並以非零狀態碼退出（函式 return 非零；PowerShell 以 `[Console]::Error.WriteLine` 印出訊息、設定 `$global:LASTEXITCODE = 1` 後 `return` 表達，不用 `Write-Error`，因其在 caller 設 `$ErrorActionPreference = 'Stop'` 時會變成 terminating error）。

#### Scenario: gh workflow run 失敗
- **WHEN** `gh workflow run` 返回非零 exit code（例如未登入、repo 不存在）
- **THEN** 函式印出錯誤訊息並立即退出，不繼續後續步驟

#### Scenario: 找不到 run ID
- **WHEN** 輪詢 10 秒後仍無與觸發前記下者不同的 run ID
- **THEN** 函式印出「error: 找不到 workflow run（輪詢 10 秒仍未出現新 run），請到 GitHub Actions 頁面確認」並退出非零

#### Scenario: run watch 失敗
- **WHEN** `gh run watch --exit-status` 返回非零（run 失敗或被取消）
- **THEN** 函式以同樣的非零 exit code 退出
