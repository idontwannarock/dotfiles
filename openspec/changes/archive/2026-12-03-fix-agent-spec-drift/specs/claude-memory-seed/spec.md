## MODIFIED Requirements

### Requirement: apply 在任何情況下 SHALL exit 0

`claude-memory-seed apply` SHALL 以 exit code 0 結束,無論寫入是否成功。寫入失敗
(目標唯讀、磁碟已滿、權限不足、`jq` 失敗)SHALL 以 stderr 訊息呈現,SHALL NOT 反映在
退出碼上。

此不變量 SHALL 由 script 自身保證,而非依賴呼叫端包裝:呼叫端有兩處(Claude `SessionStart`
hook 與全域 `post-checkout` dispatcher),其中 `SessionStart` 的 hook command 是裸呼叫,
非零退出會使 session 啟動報錯。

#### Scenario: 寫入目標唯讀時仍 exit 0

- **WHEN** 於一個不可寫的專案目錄執行 apply
- **THEN** exit code 為 0,且失敗原因出現在 stderr

#### Scenario: 護欄拒絕時 exit 0

- **WHEN** 於任一受護欄拒絕的位置執行 apply
- **THEN** exit code 為 0

### Requirement: apply:自動遷移既有記憶並依覆寫政策寫入

`claude-memory-seed apply` SHALL 在目標 `~/.agent/memory/<id>/` **不存在或為空**時,依序尋找
既有記憶來源並將其 `memory/` 內容 `mv` 進目標(第一個命中即止):

1. 已退役的根 `~/.claude/memory/<id>/`;
2. 該退役根下更舊的 basename 方案 `~/.claude/memory/<basename(id_root)>/`;
3. Claude 預設的 `~/.claude/projects/<claude-id>/memory/`。

來源 ③ SHALL NOT 以字串拼接 `<id>` 求得路徑,因為 Claude 的 slug 編碼與本工具不同(實測
Claude 額外把 `_` 轉為 `-`,如 `cashback_api` → `cashback-api`)。改為 SHALL 掃描
`~/.claude/projects/*/`,將候選目錄 basename 與 `<id>` 兩邊的 `[-_.]` 一律正規化為 `-` 後
比對,取第一個 `memory/` 非空的命中者,並將實際採用的來源印至 stderr。
`~/.claude/projects/` 不存在時 SHALL 安靜略過該來源。

遷移 SHALL 只搬 `memory/`,不動同層 transcripts。當目標**已有內容**時 SHALL NOT 搬移或覆蓋。`jq` 不可用時 SHALL 安靜 no-op。

寫入 `autoMemoryDirectory` 的覆寫政策:現值**缺**、或現值開頭為受管根(`~/.agent/memory/`、
`~/.claude/memory/` 或 `~/.claude/projects/`)→ SHALL 寫入 canonical 目標(含把舊 basename 值
升級為 path-slug,以及把退役根 `~/.claude/memory/` 的值升級為 `~/.agent/memory/`);
現值指向受管根**以外**(使用者刻意自訂)→ SHALL NOT 覆寫。寫入 SHALL 保留檔內其他 key 並以
LF 結尾。

#### Scenario: 從 Claude 預設位置遷移

- **WHEN** 首次 apply,`~/.agent/memory/<id>/` 不存在但對應的 `~/.claude/projects/<claude-id>/memory/` 有內容
- **THEN** 該 `memory/` 內容被搬到 `~/.agent/memory/<id>/`,transcripts 留在 `projects/<claude-id>/`

#### Scenario: 從退役的 `~/.claude/memory/` 根遷移

- **WHEN** `~/.agent/memory/<id>/` 不存在或為空,而 `~/.claude/memory/<id>/` 有內容
- **THEN** apply 將其 rename 為 `~/.agent/memory/<id>/`,退役根下不留殘骸

#### Scenario: 升級退役根的 settings 值

- **WHEN** settings 的 `autoMemoryDirectory` 現值為 `~/.claude/memory/<id>`
- **THEN** apply 將其改寫為 `~/.agent/memory/<id>` —— 退役根列在受管根內正是為了讓尚未套用的機器能被推進

#### Scenario: 來源路徑含底線仍能命中

- **WHEN** 專案路徑為 `.../cashback_api`(我方 `<id>` 含 `_`),而 Claude 的桶名為
  `-...-cashback-api`(含 `-`),且該桶的 `memory/` 有內容
- **THEN** 正規化比對命中該桶並完成遷移

#### Scenario: projects 目錄不存在時不報錯

- **WHEN** `~/.claude/projects/` 不存在,執行 apply
- **THEN** 略過來源 ②,不因 glob 未展開而失敗,exit 0

#### Scenario: 升級舊 basename 目錄

- **WHEN** 既有 `~/.claude/memory/<basename(id_root)>/` 存在而 path-slug 目標尚不存在
- **THEN** apply 將其 rename 為 `~/.agent/memory/<id>/`,並把 settings 的舊 basename 值升級為 path-slug

#### Scenario: 目標已有內容則不覆蓋

- **WHEN** `~/.agent/memory/<id>/` 已有內容
- **THEN** apply 不搬移、不覆蓋,僅確保 settings 指向它

#### Scenario: 尊重受管根以外的自訂值

- **WHEN** settings 的 `autoMemoryDirectory` 指向 `~/.agent/memory`、`~/.claude/memory` 與 `~/.claude/projects` 以外的路徑
- **THEN** apply 保留該值不動

#### Scenario: 保留既有 settings 的其他 key

- **WHEN** 目標 `.claude/settings.local.json` 已含 `permissions.allow` 等其他 key
- **THEN** 寫入後那些 key 原封不動,僅新增/更新 `autoMemoryDirectory`

#### Scenario: 重複執行 idempotent

- **WHEN** 對同一專案連續執行 apply 兩次
- **THEN** 第二次目標已有內容、值已為 canonical → 不搬移、不產生變更
