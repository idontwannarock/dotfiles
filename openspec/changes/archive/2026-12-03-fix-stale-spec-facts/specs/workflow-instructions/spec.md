## MODIFIED Requirements

### Requirement: OpenSpec 流程必須使用 worktree
OpenSpec 流程需要隔離時 SHALL 依 `~/.agent/reference/dev-workflow-isolation.md` 建立獨立工作區,建立規則見 `~/.agent/reference/git-worktree-hazards.md`;無其他 active workflow 時得直接在主 repo 開 branch。`worktree` skill 已刪除。

#### Scenario: 開始 OpenSpec 流程
- **WHEN** 使用者確認要使用 OpenSpec 流程且存在其他 active/paused workflow
- **THEN** Claude SHALL 先 fetch 並 rebase main,再依 `dev-workflow-isolation` reference 從主 checkout 以最新 `main` 為明確起點建立 worktree,並先把 session 移入該 worktree,然後才開始後續步驟

### Requirement: 大型核心流程
大型流程 SHALL 以 grill 開場收斂共識,並在實作與收尾套用紀律 skills。在 sync-specs/archive 階段,若 `design.md` 有標記的長青候選,SHALL 逐條對照實際 shipped 內容,將符合晉升閘門者晉升進 `context/`。review 關卡 SHALL 在 `code:review-comprehensive` 之後接續跨模型 adversarial review。在 `finish-branch` 之前 SHALL 套用團隊文件記錄步驟的判準。

#### Scenario: 大型流程步驟
- **WHEN** 選擇大型流程
- **THEN** 執行順序 SHALL 為:ensure-openspec → grill → openspec-new-change → openspec-continue-change → openspec-apply-change(可測 seam 套 tdd)→ verify(執行專案的驗證命令並讀輸出)→ openspec-verify-change → openspec validate → openspec-sync-specs（此時晉升 design.md 的長青候選進 context/）→ openspec-archive-change → git:commit → code:review-comprehensive → code:review-cross-model → 如需修正走新一輪 → 如不需修正 → [團隊文件記錄步驟] → finish-branch → [清理 upstream 已消失的分支]

#### Scenario: 晉升長青候選
- **WHEN** 大型流程進行 sync-specs/archive 且 `design.md` 含 evergreen 候選標記
- **THEN** Claude SHALL 逐條對照實際實作,將反覆適用的原則/新 domain 詞彙晉升進 `context/` 下性質相符的 concept 檔,其餘 SHALL 留在 archived `design.md`

#### Scenario: 跨模型段不阻斷流程
- **WHEN** `code:review-cross-model` 因前置條件不滿足而未執行
- **THEN** 大型流程 SHALL 依既有 review 結果繼續,SHALL NOT 停在該步驟

### Requirement: 團隊文件步驟的顯性退化
當執行前提不滿足時，此步驟 SHALL 明說原因並停下該步驟，SHALL NOT 靜默消失，亦 SHALL NOT 停下整條流程。各端能力與目標支援度的陳述 SHALL 出現在它所限制的執行指令**之前**，SHALL NOT 置於其後。

#### Scenario: 工具端無 confluence-team-doc skill
- **WHEN** 當前工具端沒有 `confluence-team-doc` skill（例如 Codex 端）
- **THEN** 流程說明 SHALL 仍呈現此步驟的存在，並明說本端無對應能力、需於具備該能力的工具端執行
- **AND** SHALL NOT 以條件式渲染讓此步驟在該端整段消失

#### Scenario: 目標為尚未支援的 space
- **WHEN** `Doc Target` 指向 `confluence-team-doc` 尚未支援的 Confluence space
- **THEN** Claude SHALL 明說該 space 尚未支援、需先泛化 `confluence-team-doc` 的座標
- **AND** SHALL NOT 嘗試以團隊 space 的座標寫入其他 space
- **AND** SHALL 繼續執行 `finish-branch`，SHALL NOT 停在該步驟

#### Scenario: 能力陳述先於執行指令
- **WHEN** 流程說明同時包含「交給 `confluence-team-doc` 執行」與「本端是否具備該能力」兩項敘述
- **THEN** 能力敘述 SHALL 排在執行指令之前
- **AND** SHALL NOT 讓渲染後的順序變成先下達指令、後才否定其可行性
