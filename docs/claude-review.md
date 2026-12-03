# Claude Code 的 review 流程

`code:review-*` 與 `/code:review-architecture` 的檔案方位與實跑經驗。從 [claude-code.md](claude-code.md) 搬出，內文不變。

## Code Review（`code:review-*`）

四支指令共用一組 **lens**：`~/.agent/reference/review-lenses/` 下的純檔案，一個
檔案一個觀點。flow 指名要跑哪幾個，reviewer 自己去讀。

| Flow | Lens |
|------|------|
| `code:review-comprehensive` | 全部七個 ＋ confidence 過濾 ＋ cross-model 反駁 |
| `code:review-surgical` | correctness、design |
| `code:review-cross-model` | 不用 lens——把結論丟給別的 model 家族反駁 |
| `code:review-architecture` | 不用 lens——看整棵樹的結構，不看 diff |

原本有八支。`review-linus`、`review-security`、`review-spec`、`review-types`、
`review-uncommitted` 已退役：它們不被 surgical/comprehensive 呼叫（那兩支直接吃
lens 檔案），是各自獨立的入口，而 508 份 transcript 裡一次都沒被用過——卻每個
session 都在付 description 的 token。`code:review-architecture` 同時併入這個命名空間，改名
`code:review-architecture`。

七個 lens：`correctness`、`failure-handling`、`tests`、`design`、`comments`、
`conventions`、`security`。切法的原則是**一條 finding 只屬於一個 lens**；兩個
lens 同時回報同一件事是邊界沒切好，不是互相佐證。

`security` lens 涵蓋 OWASP Top 10 中 diff 看得出來的部分：injection（含 XXE）、
SSRF、CSRF、設定錯誤、身分驗證、密碼外洩、加密、反序列化。

### 範圍判定

surgical 與 comprehensive 共用 `.chezmoitemplates/skills/code-review-scope.md`。

- 給 branch 名稱時，比對的基準是 remote 的預設分支（`origin/HEAD`）。查不到時依序用
  `main`、`master`，都沒有就問使用者。不寫死 `main`，因為本機有 `master` 為預設的 repo。
- 給 PR 編號要靠 `gh`，只對 GitHub 有效。沒有 `gh`、未登入，或 remote 不是 GitHub
  （例如公司 GitLab）時，flow 停下來請使用者改給 branch 名稱或 commit 範圍。

### 為什麼是檔案，不是 agent

agent 與 skill 的 `description` 會**預載入每個 session** 的 system prompt——模型
必須先看見才能決定要不要路由過去。只有 body 是 lazy。所以一個從沒被叫用的 agent
仍然每個 session 都在收費。

觀點內容曾經是七個 agent，約 12KB description，等於「無論今天有沒有 review 都付
費」。改成檔案後，flow 已經決定要跑哪個 lens 了，檔案可以躺在磁碟上直到那一刻。
順帶解決了另一半：Codex 以前拿到的是一張列著 Claude 端 agent 名字的表，那些名字它派
不出去，真正的 lens 內容一行都沒有。現在兩邊指向同一批路徑。（Codex 0.153.4 有
`spawn_agent`，但它派的是自己的 agent，不是這張表上的名字。）

### reviewer agent

`~/.claude/agents/reviewer.md` 是唯一留下的 agent，`tools: Read, Grep, Glob`。
維護這個目錄的規則與歷史見 [claude-agents.md](claude-agents.md)。

這一行是唯讀性的**唯一**強制點。省略 `tools` 等於繼承全部工具，包含 `Write` 與
`Edit`——舊的七個 agent 全都是這樣，所以指令裡那句 "Do not modify code" 從來只是
散文。

### 守衛

`tests/review-lens-refs.test.sh` 雙向檢查：flow 指名的 lens 都存在，存在的 lens 都
有 flow 指名。後者才是關鍵——少一個 lens 第一次跑 flow 就會現形，多一個永遠不會。
另外掃描所有共用 body，確認七個退役 agent 名字沒有復活。

沒有任何東西在 render 期解析 lens 路徑，所以打錯字的 flow 會 render 成功、apply
成功，直到 review 當下才在 subagent 裡失敗。

## Arch Review（`/code:review-architecture`）

整庫架構體檢。行為契約見 [`openspec/specs/review-architecture/spec.md`](../openspec/specs/review-architecture/spec.md)——它定義了跨工具部署形狀、兩階段掃描紀律、判準來源分層與降級可見性、pickup 相容的產出格式，以及「只診斷不動刀」的邊界。本節只記檔案方位與實跑經驗。

### 組件

| 角色 | 檔案 |
|---|---|
| Claude command | `dot_claude/commands/code/review-architecture.md.tmpl` |
| Codex skill | `dot_codex/skills/review-architecture/SKILL.md.tmpl` |
| 共用 body | `.chezmoitemplates/skills/review-architecture.md` |

### 使用方式

預設掃整庫，可傳路徑縮限：`/code:review-architecture src/payment`。

產出寫到 `~/.agent/handoffs/<repo-slug>/<YYYY-MM-DD-HHMM>__review-architecture.md`，用 `/pickup <id>` 接手選中的候選。

### 何時該跑

刻意**不掛進 dev-workflow 或 finish-branch**。正確頻率是里程碑、或數個 change 累積之後。

**預期會有很多次「沒有候選」。** 首次實跑（`chat_setting_api`，194 檔）就是這個結果：`domain/` 完全沒 import `spring.*`、最大檔 163 行、無同名 class；唯一的訊號是 `sensitiveword` 與 `whitelistdomain` 兩條垂直線的 package 結構 1:1 對稱，但把 domain 名詞正規化後對角比對，139 行的檔案仍有 109 行不同 —— 是兩個真正不同的模型（一個以 `(scope, category)` 為粒度，一個是 default + per-BU），硬抽共用抽象反而會逼簡單的那邊揹上不需要的維度。

這正是預期行為，不是白跑：**對稱的是 package 形狀，不是邏輯**，而前者是優點。

### 維護備註

- Per-session cache（`session-<id>.cache`、`reminded-<id>-<tier>`）無自動清理機制；單檔 7B、無功能影響。真要清空可手動 `rm ~/.cache/claude-handoff/session-* ~/.cache/claude-handoff/reminded-*`（保留 `latest.cache`）。
