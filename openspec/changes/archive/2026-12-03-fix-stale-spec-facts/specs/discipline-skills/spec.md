## RENAMED Requirements

- FROM: `### Requirement: worktree 與 finish-branch 雙架構支援`
- TO: `### Requirement: finish-branch 收尾行為`

## MODIFIED Requirements

### Requirement: 跨工具部署
四個自家流程/紀律 skills(`grill`、`tdd`、`diagnose`、`finish-branch`)SHALL 以 chezmoi shared-body(`home/.chezmoitemplates/skills/<name>.md`)+ per-tool name-map wrapper 部署,Claude 與 Codex 共用同一份身體。

#### Scenario: chezmoi apply 後雙工具可用
- **WHEN** `chezmoi apply` 完成
- **THEN** `~/.claude/skills/<name>/SKILL.md` 與 `~/.codex/skills/<name>/SKILL.md` SHALL 存在且由同一份 shared body 渲染,skill 引用依各工具 name-map 呈現(Claude 用 namespaced 名稱、Codex 用 `$` sigil)

#### Scenario: 不再依賴 superpowers symlink
- **WHEN** 檢查 `~/.codex/skills/`
- **THEN** SHALL NOT 存在指向 Claude plugin cache 的 superpowers symlink,`install-superpowers-codex.sh` SHALL 不存在於 chezmoi source

#### Scenario: 已退役的 coordinate 不留部署殘骸
- **WHEN** 在任何曾部署過 `coordinate` 的機器上執行 `chezmoi apply`
- **THEN** `~/.claude/skills/coordinate` 與 `~/.codex/skills/coordinate` SHALL 被移除——兩個路徑 SHALL 列在 `home/.chezmoiremove`,因為只刪 source 只會讓 chezmoi 停止管理,已部署的副本會留下

### Requirement: tdd 循環紀律
`tdd` SHALL 只在預先同意的 seam 上測試(seam 於 grill / design 階段決定並記錄於 design.md),以垂直切片循環:red before green、一次一片、refactoring 不在循環內、mock 只在系統邊界。

#### Scenario: 實作期間套用
- **WHEN** `openspec-apply-change` 進行中且任務有可測 seam
- **THEN** Claude SHALL 依 tdd 循環實作(先看測試失敗,再寫實作)

#### Scenario: 無可測 seam
- **WHEN** 任務無可測 seam 或不值得建測試設施
- **THEN** Claude SHALL 明說跳過 tdd,結果正確性由完工前執行專案驗證命令把關

### Requirement: finish-branch 收尾行為
`finish-branch` SHALL 以「主 checkout 與 linked worktree」判定每一步的工作目錄:rebase 在 worktree 內執行,整合與處置在主 checkout 執行,不依賴外部 override 說明。`worktree` skill 已刪除,建立隔離工作區的規則見 `workflow-instructions`。

#### Scenario: finish-branch 選項行為
- **WHEN** 使用者選擇 Keep 或 Push + PR(PR 尚未 merge)
- **THEN** `finish-branch` SHALL 保留 worktree 與 branch,SHALL NOT 移除 active_workflows row(僅更新 status/step)

#### Scenario: finish-branch 失敗中止
- **WHEN** merge/rebase 序列中任一命令失敗(含 `--ff-only` 失敗)
- **THEN** `finish-branch` SHALL 立即停止,SHALL NOT 執行後續 dispose 或 row 移除,並回報狀態

#### Scenario: Discard 確認 gate
- **WHEN** 使用者選擇 Discard(捨棄未 merge 的工作)
- **THEN** `finish-branch` SHALL 在執行 `git branch -D` 前再次向使用者確認

#### Scenario: Push + PR 的 PR 合併後收尾
- **WHEN** 使用者選擇 Push + PR 且該 PR 已 merge
- **THEN** `finish-branch` SHALL 先同步 base,並確認 branch 的樹狀內容已完整落在 base 上,確認後才處置 branch/worktree 並移除 active_workflows row
- **AND** SHALL NOT 以 `git branch -d` 的祖先關係檢查作為該判準;squash 與 rebase merge 會改寫 commit,使該檢查對已合併與未合併的 branch 給出相同結果
- **AND** 該內容比對 SHALL 限縮於 branch 自身變更過的路徑;未限縮的全樹比對會在 base 於 PR 開啟期間前進時誤報,而 base 前進屬正常情形

#### Scenario: 兩處 `git branch -D` 的把關不對稱
- **WHEN** 有人主張為 Push + PR 收尾的 `git branch -D` 補上使用者確認,或反過來移除 Discard 的確認 gate
- **THEN** SHALL NOT 採納。兩者風險不同:Discard 銷毀的是未合併的成果,Push + PR 收尾在此之前已有內容比對把關
- **AND** 為每次例行清理加設確認會使該 gate 被學會忽略,而被學會忽略的 gate 比沒有 gate 更糟

#### Scenario: linked worktree 下收尾
- **WHEN** 在 linked worktree 執行 `finish-branch` 的本地 merge
- **THEN** SHALL 先在 worktree 內 rebase `main`,再回到主 checkout 以 `--ff-only` merge;merge 確認完成後才處置 worktree 與 branch,全程不需查閱額外 override 文件

## REMOVED Requirements

### Requirement: verify-done 證據紀律

**Reason**: `verify-done` skill 已刪除(#172),`home/.chezmoiremove` 已列名清除部署殘骸。

**Migration**: 規則成為 `home/.chezmoitemplates/user-system-prompt.md` 的 *Evidence before assertions*:宣稱完成、修好或通過之前,必須實際執行驗證命令並讀輸出;失敗如實回報。
