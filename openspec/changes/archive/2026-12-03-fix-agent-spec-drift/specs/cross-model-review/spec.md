## MODIFIED Requirements

### Requirement: 對造的沙箱預授權以 per-kind profile 表提供

kind-specific 的啟動參數與結束指令 SHALL 外置於 tool-neutral 的 reference(`~/.agent/reference/cross-model-counterparts.md`),body SHALL 僅保留演算法並於執行時查表。body SHALL NOT 內含任何 kind 專屬的旗標或指令字串。

啟動時 SHALL 依該表預授權,使 findings 目錄可寫。預授權 SHALL NOT 被視為 repo 唯讀的保證:沒有任何受測的 agent 種類能做到「某子目錄可寫、其餘唯讀」,因此對 repo 的保護是**偵測而非預防**,SHALL 以派工前後的工作樹比對偵測寫入(見「工作樹以偵測而非預防把關」)。

理由:協定要求對造做的唯一一次寫入,正是預設沙箱最可能攔下的動作;而攔下的形式是核准對話框,即 `blocked`,亦即失敗。未預授權時,成功路徑對有沙箱的對造是系統性走不通的。

#### Scenario: 有 profile 的 kind
- **WHEN** 對造的 kind 在 profile 表中有對應列
- **THEN** SHALL 以該列的啟動參數啟動,使 findings 檔的寫入不觸發核准

#### Scenario: 無 profile 的 kind
- **WHEN** 對造的 kind 在表中無對應列
- **THEN** SHALL 以預設參數派工並跳過禮貌退出,SHALL NOT 以類比其他 kind 的方式猜測旗標或指令字串

#### Scenario: 對造的工作目錄為 repo
- **WHEN** 建立對造所在的 pane
- **THEN** 其工作目錄 SHALL 為 repo,findings SHALL 寫入 repo 內已被 gitignore 的 scratch 目錄
- **AND** 理由為 session 歸檔:agent 的 transcript 依其工作目錄歸檔,置於拋棄式路徑會使該次 review 對話對其所審之專案不可檢索

#### Scenario: 沙箱只負責限制寫入範圍不超出 repo
- **WHEN** 對造的 kind 具備可用沙箱
- **THEN** 啟動參數 SHALL 將其寫入範圍限縮於 repo,SHALL NOT 宣稱其對 repo 內容唯讀 —— 受測的 kind 皆無法做到「某子目錄可寫、其餘唯讀」

#### Scenario: 未經實測的 profile 列
- **WHEN** 某列尚未在真機上端到端驗證
- **THEN** 該列 SHALL 標示為未驗證;啟動失敗或仍被 blocked 時 SHALL 退化並回報,SHALL NOT 臨場改寫旗標繞過
