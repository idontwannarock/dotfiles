# chezmoi-apply-resilience Specification

## Purpose

Apply 期間的抗中止能力:apply 中止時「字典序在後的 target 靜默落空」必須對使用者可見。
## Requirements
### Requirement: apply 中止 SHALL 對使用者明示後續 target 未部署

系統 SHALL 在 `chezmoi apply` 或 `chezmoi update` 非零退出時,主動告知使用者字典序在其後的 target 未部署,並報出待處理項目筆數。

chezmoi 依 target path 字典序處理且沒有 skip-on-error,任一 target 失敗會使字典序在其後的
所有 target 靜默落空;chezmoi 自身的輸出不會揭露這件事。

#### Scenario: apply 失敗時印出警告與待處理筆數

- **WHEN** 使用者在互動 shell 執行 `chezmoi apply` 或 `chezmoi update` 且該命令非零退出
- **THEN** 終端印出警告,說明字典序在失敗項之後的 target 未部署,並附上目前待處理的項目筆數

#### Scenario: 成功路徑不受影響

- **WHEN** `chezmoi apply` 或 `chezmoi update` 以 0 退出
- **THEN** 不印出任何額外輸出,且不執行 `chezmoi status`

#### Scenario: 其他 chezmoi 子命令不受影響

- **WHEN** 使用者執行 `chezmoi status`、`chezmoi diff` 等其他子命令,無論退出碼為何
- **THEN** 行為與未包裝時完全相同

#### Scenario: 三個 shell 皆具備此行為

- **WHEN** 使用者在 pwsh、bash 或 zsh 的互動 shell 中觸發 apply 失敗
- **THEN** 三者都印出同一則警告

