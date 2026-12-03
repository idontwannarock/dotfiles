## MODIFIED Requirements

### Requirement: Code review 必做
所有 OpenSpec 流程 SHALL 在 archive 後執行 code review。大型流程 SHALL 額外執行跨模型 adversarial review;小型流程 SHALL NOT 執行。

#### Scenario: 小型流程 review
- **WHEN** 小型流程 archive 完成
- **THEN** Claude SHALL 執行 `code:review-surgical`

#### Scenario: 小型流程不做跨模型 review
- **WHEN** 小型流程 archive 完成
- **THEN** Claude SHALL NOT 自動執行 `code:review-cross-model` —— 小型 change 的訊號密度不足以支撐該關卡,例行化會使其被學會忽略

#### Scenario: 大型流程 review
- **WHEN** 大型流程 archive 完成
- **THEN** Claude SHALL 執行 `code:review-comprehensive`,並接續執行 `code:review-cross-model`

#### Scenario: Review 發現需要修正
- **WHEN** code review 結果需要修正
- **THEN** Claude SHALL 與使用者確認修正範圍,確認後在同一工作區從 openspec-new-change 開始新一輪 change

#### Scenario: 跨模型分歧項的處置
- **WHEN** 跨模型 review 產出分歧項(僅單造提出且對造未表態)
- **THEN** Claude SHALL 將分歧項連同兩造理由呈給使用者裁決,SHALL NOT 逕自決定是否納入修正範圍

#### Scenario: Review 通過
- **WHEN** code review 通過不需修正
- **THEN** Claude SHALL 先套用團隊文件記錄步驟的判準,再繼續執行 `finish-branch`

### Requirement: Git 整合行為
OpenSpec 流程中的 Git 操作 SHALL 遵循定義的整合行為，包含同步、merge、清理等時機。

#### Scenario: 流程開始前同步
- **WHEN** OpenSpec 流程開始
- **THEN** Claude SHALL fetch 並 rebase 確保 main 是最新的（已在 worktree 上的 session 除外）

#### Scenario: Merge 前 rebase
- **WHEN** 執行 `finish-branch`
- **THEN** Claude SHALL 在 merge 前先 rebase main，有 conflict 暫停問使用者

#### Scenario: 清理分支
- **WHEN** merge 完成後
- **THEN** Claude SHALL 自動建議清理 upstream 已消失的本地分支

## REMOVED Requirements

### Requirement: 文件語言為中文
**Reason**: 全域 CLAUDE.md 實際為英文（`home/.chezmoitemplates/user-system-prompt.md` 不含中文字），spec 與現況不符。
**Migration**: 改為「文件語言為英文」，見下方 ADDED 要求。

## ADDED Requirements

### Requirement: 文件語言為英文
全域 CLAUDE.md 的內容 SHALL 以英文撰寫。

#### Scenario: 語言一致性
- **WHEN** 安裝腳本將 CLAUDE.md 部署到 ~/.claude/
- **THEN** 使用者看到的全域指令 SHALL 為英文
