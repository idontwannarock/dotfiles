## MODIFIED Requirements

### Requirement: finish-branch 收尾行為
`finish-branch` SHALL 以「主 checkout 與 linked worktree」判定每一步的工作目錄:rebase 在 worktree 內執行,整合與處置在主 checkout 執行,不依賴外部 override 說明。`worktree` skill 已刪除,建立隔離工作區的規則見 `workflow-instructions`。

#### Scenario: finish-branch 選項行為
- **WHEN** 使用者選擇 Keep 或 Push + PR(PR 尚未 merge)
- **THEN** `finish-branch` SHALL 保留 worktree 與 branch,SHALL NOT 讀寫 `active_workflows.md`(該檔的列由呼叫它的流程擁有,見 `workflow-concurrency`)

#### Scenario: finish-branch 失敗中止
- **WHEN** merge/rebase 序列中任一命令失敗(含 `--ff-only` 失敗)
- **THEN** `finish-branch` SHALL 立即停止,SHALL NOT 執行後續 dispose 或 row 移除,並回報狀態

#### Scenario: Discard 確認 gate
- **WHEN** 使用者選擇 Discard(捨棄未 merge 的工作)
- **THEN** `finish-branch` SHALL 在執行 `git branch -D` 前再次向使用者確認

#### Scenario: Push + PR 的 PR 合併後收尾
- **WHEN** 使用者選擇 Push + PR 且該 PR 已 merge
- **THEN** `finish-branch` SHALL 先同步 base,並確認 branch 的樹狀內容已完整落在 base 上,確認後才處置 branch/worktree;`active_workflows.md` 的列由呼叫它的流程移除(見 `workflow-concurrency`)
- **AND** SHALL NOT 以 `git branch -d` 的祖先關係檢查作為該判準;squash 與 rebase merge 會改寫 commit,使該檢查對已合併與未合併的 branch 給出相同結果
- **AND** 該內容比對 SHALL 限縮於 branch 自身變更過的路徑;未限縮的全樹比對會在 base 於 PR 開啟期間前進時誤報,而 base 前進屬正常情形

#### Scenario: 兩處 `git branch -D` 的把關不對稱
- **WHEN** 有人主張為 Push + PR 收尾的 `git branch -D` 補上使用者確認,或反過來移除 Discard 的確認 gate
- **THEN** SHALL NOT 採納。兩者風險不同:Discard 銷毀的是未合併的成果,Push + PR 收尾在此之前已有內容比對把關
- **AND** 為每次例行清理加設確認會使該 gate 被學會忽略,而被學會忽略的 gate 比沒有 gate 更糟

#### Scenario: linked worktree 下收尾
- **WHEN** 在 linked worktree 執行 `finish-branch` 的本地 merge
- **THEN** SHALL 先在 worktree 內 rebase `main`,再回到主 checkout 以 `--ff-only` merge;merge 確認完成後才處置 worktree 與 branch,全程不需查閱額外 override 文件
