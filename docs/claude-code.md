# Claude Code 設定

Claude Code 相關的個人設定檔案。

> 本文件記載操作步驟、故障排除與各能力的檔案方位。跨 change 反覆適用的判斷依據(為什麼這樣設計)在 [`context/`](../context/index.md);可驗收的行為契約在 `openspec/specs/`。

## 目錄結構

```
tools/statusline/           # 自訂狀態列程式
    statusline.go

dot_claude/                 # ~/.claude/ 設定（chezmoi 管理）
├── CLAUDE.md               # 全域指令
├── commands/               # Commands（非 exact_）
│   ├── git/                # Git 操作簡寫指令
│   └── code/               # Code Review 指令
├── skills/                 # 自家 discipline skills（非 exact_）
├── output-styles/          # Output styles（非 exact_）
├── hooks/                  # Hook 腳本
└── exact_agents/           # Agents（exact_：自動清理移除的檔案）——只有 reviewer 一個
```

`commands/`、`skills/` 與 `output-styles/` 刻意**不用** `exact_` 前綴——這幾個目錄天生會有 plugin 寫入的、機器專屬的、或實驗中的檔案（本機實測即有 3 個未受管理的 command）。`exact_agents/` 則是 chezmoi 獨佔，用 `exact_` 才對。

注意 `exact_` 是**單層**語意：`exact_agents/` 只管 `~/.claude/agents/` 的直接子項。底下若加子目錄，子目錄本身也要帶 `exact_`，否則其中被刪除的檔案永遠不會被修剪，而且是靜默的——apply 退出碼 0、`chezmoi diff` 空白、`chezmoi status` 也不列出。

因此退役一個 command/skill/output style 時，必須在 `home/.chezmoiremove` 點名該路徑，移除才會傳播到每台機器。

### Output style（ELI5）同時給 Claude 與 Codex

Output style 的內文只有一份：`home/.chezmoitemplates/output-style.md`。兩個薄 wrapper 取用它：

- Claude：`home/dot_claude/output-styles/ELI5.md.tmpl`，加 frontmatter，內文用 `{{ template }}`。
- Codex：`home/dot_codex/AGENTS.md.tmpl`，接在共用 prompt 後面，標題 `# Output style`。

Codex 沒有 output style 這個檔案類型，所以內文以一般指令的形式進 `AGENTS.md`。約束力是否與 Claude 相同，未確認。

內文含三組可檢查的規則，改寫自 [ste-zht](https://github.com/dualface/ste-zht)（MIT）：寫作規則、10 個狀態詞、固定回報模板。另有兩條自家的規則，不在 ste-zht 裡：「解釋深度隨使用者熟悉度調整」，以及「寫之前先確認讀者與下一步」。後者對應 ISO 24495-1 的讀者與用途原則。此 style 只涵蓋 ASD-STE100 與 ISO 24495-1 的一部分，不得聲稱完全符合：STE 缺核准詞典、名詞串限制、時態限制；ISO 缺「用讀者測試」的流程。

寫作規則適用於所有產出的文字：回覆、commit message、PR/MR 描述、錯誤訊息、docs 與工作對話。這條原本在 `user-system-prompt.md` 的「Prose you produce」，已併入 `output-style.md`。`user-system-prompt.md` 不再有寫作規則，換成別的 output style 時不會與它衝突。

改內文時改 `output-style.md`，不要改 wrapper。不要把這份內文放進 `user-system-prompt.md`：那份同時是 `CLAUDE.md`，Claude 會讀到兩次。

## Global Instructions (CLAUDE.md)

全域指令檔，設定 Claude Code 的預設行為。

### 預設工作流程

安裝後，Claude Code 在收到實作需求時會先詢問是否要使用 **OpenSpec** 流程
（Small / Large / Skip）。流程與紀律全部由自家 cross-tool skills 提供
（chezmoi shared-body + per-tool name-map，Claude / Codex 同一份身體）：

| Skill | 角色 |
|-------|------|
| `dev-workflow` | Orchestrator — 流程選擇、workspace 隔離、OpenSpec 生命週期 |
| `grill` | Large 流程前端 — 一次一題訪談，共識確認前不動工；結論直接進 openspec artifacts |
| `tdd` | 實作紀律 — 只在預先同意的 seam 測試、red before green、垂直切片 |
| `diagnose` | Bug 進入點 — 先建 feedback loop 才准提假設；根因餵進 proposal 的 Why |
| `finish-branch` | 分支收尾 — merge/PR/處置；worktree 的四個靜默陷阱查 `~/.agent/reference/git-worktree-hazards.md` |

瑣碎任務（改 typo、一行修改）會自動跳過詢問。

### 工具型 skill：`efk-query`

`efk-query` 已移到公司的 `shoalter-agent-skills` repo，由那邊的 `install-skills` 安裝，
不再由 chezmoi 管。憑證與站台事實仍在 `~/.agent/local/efk/` 與 `~/.agent/local/efk.md`。

設計討論的結論不寫獨立文件 — `grill` 直接分流進
`openspec/changes/<change>/` 的 design.md / proposal.md / spec deltas。
（歷史脈絡:舊流程用 superpowers `brainstorming`/`writing-plans`,需要把
design doc 改道到 `~/.local/share/superpowers/<repo>/`;該機制已隨
rework-dev-workflow-skills change 退役。superpowers plugin 已於
remove-superpowers-plugin change 移除,流程紀律全改由 `~/.claude/skills/` 自家 skills 提供。
該次移除只停止安裝、uninstall 靠手動,已套用過的機器因此留著 plugin;
retire-superpowers-plugin-cleanup change 改由 `install-03-claude-config`
主動 uninstall 並清 cache,移除才隨 apply 收斂到每台機器。)

### 外部 skill：herdr

上面那張表都是自家寫的。目前唯一一份**向上游同步**的 skill 是 `herdr` ——
[herdr](https://herdr.dev/) 是專為 coding agent 設計的終端多工器（workspace / tab / pane，
會辨識 pane 裡跑的是哪個 agent 及其 idle/working/blocked/done 狀態），
它附的 skill 讓 agent 透過 CLI 與 unix socket 反過來操作 herdr 自己：開 pane、
起另一個 agent、送 prompt、等它做完、讀回輸出。派工給 Codex 因此不必刮螢幕。

它**不走 chezmoi 檔案管理**，body 也不在 repo 裡。
`run_onchange_install-herdr-skill.sh.tmpl` 執行本機的 `herdr --skill`（v0.8.0 新增，
印出該顆 binary 內建的 skill），驗過再寫進 `~/.claude/skills/herdr/` 與
`~/.codex/skills/herdr/`。**完全不碰網路。**

| 項目 | 值 |
|------|-----|
| 來源 | 本機 binary 的 `herdr --skill` |
| 版本來源 | 本機 binary，不是 repo 裡的 pin |
| 安裝者 | `home/run_onchange_install-herdr-skill.sh.tmpl` |
| 部署 | `.claude/skills/herdr/`、`.codex/skills/herdr/` |

三個設計選擇，都有具體理由：

1. **跟本機 binary 對齊，而不是釘在 repo。** herdr 會自己更新（`herdr update`、
   stable/preview channel），repo 這端釘任何版本都只是猜。skill 的內容是 CLI
   語法教學，跟 binary 對不上就會教 agent 用不存在的指令，而且不會報錯。

2. **從 binary 取，而不是從 GitHub 抓。** 早期版本讀 `herdr --version` 再去組
   `raw.githubusercontent.com/<org>/herdr/v<版本>/<路徑>`。那條路有三個各自獨立的
   斷點，全部實測踩過：`semverCompare` 預設**排除 prerelease**，所以 preview 版
   （`0.8.0-preview.<date>-<sha>`）會讓 `>=0.8.0` 回 false，選到 v0.8.0 搬走前的舊
   路徑；preview 的 git tag 是 `preview-<date>-<sha>`，`v<版本>` 根本組不出來，一律
   404；上游 org 還從 `ogulcancelik` 改名 `herdrdev`（目前靠 GitHub redirect 續命）。
   `herdr --skill` 讓「skill 對得上 binary」從推導變成結構保證，三個斷點一次消失。

3. **用腳本而不是 `.chezmoiexternal.toml`。** external 抓不到檔案時 chezmoi
   整個指令 exit 1 中止，字典序排在後面的 target 全部靜默落空（見 README 的
   Troubleshooting）。腳本能失敗軟著陸：`herdr --skill` 失敗（例如 binary 舊於
   0.8.0，沒有這個 flag）或內容驗不過，就保留現有檔案、印 `!!` 警告、正常結束。

4. **平台判斷用「有沒有這個 binary」，不用 OS。** `lookPath "herdr"` 失敗時整支
   腳本渲染成空字串，沒裝 herdr 的機器自動不適用，不需要 `.chezmoiignore` 條件。
   ⚠️ 這條原本的註解寫著「Windows 沒有 herdr」—— 自 herdr Windows preview beta 起
   **不再成立**，裝了就會跑。Windows 的細節與陷阱見 [herdr.md](herdr.md)。

`run_onchange_` 的 key 是渲染進腳本的版本號，所以**只有本機 herdr 換版時才重跑**。
寫入前會驗 frontmatter 起始、`name: herdr`、以及 description 有加引號（Codex 的 YAML
parser 比 Claude 嚴格）——拿到半截輸出時，舊的可用版本比新的壞檔案有價值。Windows 的
`herdr.exe` 吐 CRLF，寫檔前會 `tr -d '\r'` 正規化（Unix 端是 no-op）。

代價要講清楚：**body 不在 repo 裡，上游改動不經你審閱就會生效**。這是換取
「skill 永遠對得上 binary」的代價。要改回可審閱，就是把檔案 vendored 回
`.chezmoitemplates/`，並接受版本漂移要自己盯。

skill 本身另外 gate 在 `HERDR_ENV=1`，不在 herdr pane 裡會自己拒絕執行。
它的 description 偏長，會吃 Skill Listing Budget（見 [claude-context-budget.md](claude-context-budget.md)）。

實測記錄與 `pane read` 的來源陷阱見 [herdr.md](herdr.md)。

### 前置需求

- **OpenSpec CLI** (`@fission-ai/openspec`) — 由 `dev-workflow` 開場執行 `~/.agent/bin/ensure-openspec.sh` 按需安裝

## Plugins

### Plugin 清單

由 `run_onchange_install-03-claude-config` 自動安裝：

| 名稱 | 來源 | 說明 |
|------|------|------|
| slack | `claude-plugins-official` | Slack 讀寫、搜尋、Block Kit |

**已退役**（腳本以 `$retiredPlugins` 資料表驅動，在每台機器上主動 `plugin uninstall` 並清除殘留 cache，使移除收斂）：

| Plugin | 退役理由 |
|--------|----------|
| superpowers | workflow skills 已由 `~/.claude/skills/` 自家 discipline skills 取代 |
| claude-md-management、context7、playwright、commit-commands、security-guidance、pyright-lsp、jdtls-lsp、claude-code-setup | 未使用 |
| code-simplifier、pr-review-toolkit | 未使用；repo 曾有同名 agent，已隨 review lens 改制退役，與這兩個 plugin 始終無關 |
| explanatory-output-style、learning-output-style | 兩者都靠 SessionStart hook 注入輸出風格；explanatory 那段寫「可以超過長度限制」，與 `output-styles/ELI5.md` 的「短句、只給必要的」直接對衝。輸出風格單一來源＝`.chezmoitemplates/output-style.md`（`ELI5.md.tmpl` 是它的 wrapper） |
| code-review | 唯一入口是 `/code-review`，與自家 `code:review-*` 重疊；508 份 transcript 中自家版用 61 次、它 0 次 |
| elements-of-style | Strunk 的規則是修辭取向，寫給「想繼續讀下去」的讀者；commit message、MR 描述、docs、工作對話的讀者想趕快讀完。改由 CLAUDE.md/AGENTS.md §3 的 ASD-STE100 原則承擔 |
| episodic-memory | 508 份 transcript 只有 27 次實際呼叫（search 20、read 7、subagent 1），散在 9 個 session；代價是磁碟 2.3 GB（plugin cache 1.1 GB ＋ `~/.config/superpowers/` 的 archive 與 index 1.2 GB，皆為 du 實測）與安裝腳本裡一段專屬的 onnxruntime 修補。後者不在 plugin cache 底下，腳本的 cache 清理迴圈掃不到，故由 `.chezmoiremove` 點名。關鍵字查找改用 `rg` / `jq` 直接掃 `~/.claude/projects/` 的 jsonl |

> 退役一個 plugin＝往那張表加一列，**不是**把安裝那行刪掉。刪安裝行不會讓已 apply 過的機器移除它，而 `run_update-claude-plugins` 依 `enabledPlugins` 迭代，只要它的 marketplace 有動就會繼續更新它。

`superpowers-marketplace` 已隨最後一個消費者一併移除——superpowers、episodic-memory、elements-of-style 全數退役後，它沒有任何 plugin 了。腳本先刪 cache 目錄再 `marketplace remove`：marketplace 指令不清 cache。

### On-demand 工具

| 名稱 | 觸發方式 | 說明 |
|------|----------|------|
| OpenSpec | `dev-workflow` 開場步驟 | 結構化變更管理，按需安裝 CLI 並初始化專案 |
| OPSX Commands | `/opsx:*` commands | OpenSpec 工作流程指令（openspec CLI 產生） |
| Git Commands | `/git:*` commands | Git 操作簡寫 |
| Code Commands | `/code:*` commands | Code Review 指令 |

### Marketplace

| 名稱 | 來源 | 說明 |
|------|------|------|
| claude-plugins-official | `anthropics/claude-plugins-official` | 內建預設 marketplace |

#### 更新探針

`run_update-claude-plugins` 在做任何昂貴動作前，先對每個 marketplace 跑一次
`git ls-remote <repo> HEAD`，只更新真的移動過的那幾個。

`claude plugin marketplace update` 不管有沒有變都會重抓，Windows 上實測 28.4 秒；
後面的逐 plugin 迴圈再花 10.5 秒回報「已是最新」。探針一次 round-trip 就能回答同一個
問題，整段從 42.6 秒降到 3.3 秒。

比對基準是腳本自己寫的 `~/.cache/dotfiles/claude-marketplace-shas`，**不是**各 marketplace
目錄裡的 `.gcs-sha`。`.gcs-sha` 由 claude 在 marketplace 本身落地時就寫下，而逐 plugin
迴圈在那之後才跑；若那個迴圈中途死掉，`.gcs-sha` 已經是新的，探針會永遠跳過而 plugin
停在舊版。state file 只在腳本跑完才寫，中斷的那次下次會重做。

失敗行為刻意不對稱：

| 情況 | 行為 |
|------|------|
| 缺 jq／git／`known_marketplaces.json` | fail-open — 全量刷新 |
| source type 不是 `github` | fail-open — 全量刷新 |
| 遠端連不上 | fail-closed — 印 warn 後結束（離線本來也更新不了） |

刪掉 state file 就能強制一次全量刷新。

### 依賴

| 依賴 | 用途 | 備註 |
|------|------|------|
| [Claude Code](https://claude.com/claude-code) | `claude plugin` 指令 | 必須先安裝 |
| [jq](https://jqlang.github.io/jq/) | plugin hook 腳本 | Windows: `.chezmoiexternal.toml` 自動下載至 `~/.local/bin/jq.exe`；Unix: brew / apt |
| [dos2unix](https://dos2unix.sourceforge.io/) | 修復 hook CRLF (Windows) | Windows: `.chezmoiexternal.toml` 自動下載至 `~/.local/bin` |

### Plugin Scope 管理

`enabledPlugins` 支援三個 scope：

| Scope | 檔案位置 | 用途 |
|-------|----------|------|
| User | `~/.claude/settings.json` | 每個 session 都啟用（預設此專案管理的位置） |
| Project | `<repo>/.claude/settings.json` | 只在該 repo 啟用，可 commit 給 team 共享 |
| Local | `<repo>/.claude/settings.local.json` | 只在該 repo 啟用，gitignore 不分享 |

**Plugin 本體只下載一次**到 `~/.claude/plugins/cache/`（user-level），scope 只控制可見性。user-level disable 不會刪除 cache，project-level 啟用時零下載成本。

**什麼時候用 project-level？**
- Plugin 負擔大（例如 playwright 的 27 個 MCP tools），但只在特定專案需要
- Team 共享：希望隊友進 repo 就自動啟用某些 plugin

**在 project 啟用某 plugin 的步驟**

1. 確認該 plugin 已在 user-level marketplace 註冊過（`~/.claude/settings.json` 的 `extraKnownMarketplaces` 有來源）
2. 在專案根目錄建立 `.claude/settings.json`（若沒有）
3. 加入 `enabledPlugins`：
   ```json
   {
     "enabledPlugins": {
       "playwright@claude-plugins-official": true
     }
   }
   ```
4. 若要分享給 team：`git add .claude/settings.json`；只自己用：改放 `.claude/settings.local.json`（已在 Claude Code 預設 gitignore）

參考：[Claude Code settings docs](https://code.claude.com/docs/en/settings.md)

### MCP Server 的成本與 Scope 管理

**MCP 的成本是「單份 × session 數」**，不是每台機器一份。stdio server 的語意就是一 client 一 process：
每開一個 session，每個 user-scope stdio server 都會被 spawn 一次，包含那個 session 根本用不到的。
常態同時開十幾個 session 時，這個乘數就是主要的記憶體來源。

兩個把單份成本壓下來的手段（2026-07-31 實測，數字為單一 session 的 process 數）：

| 寫法 | process 數 | 多出來的是什麼 |
|------|-----------|---------------|
| `npx -y <pkg>@latest` | 3 | `npm exec` wrapper + `sh -c` 各一層 |
| 全域安裝的 binary | 1 | — |
| `chrome-devtools-mcp` 未關 telemetry | 再 +1 | usageStatistics 預設 true，會另外 spawn watchdog |

#### 這個專案的分工：安裝歸 chezmoi，連線歸各 repo

**chezmoi 只負責基礎設施。** `run_install-02-npm-tools` 把 `chrome-devtools-mcp`、`agent-browser-mcp`
全域裝好（不走 `npx`，理由見上表），讓任何 repo 想用的時候「已經在那裡」；但
`run_onchange_install-03-claude-config` **不註冊任何 user-scope server**。

判準對 stdio 與 http 不一樣，因為成本不一樣：

- **stdio**：每個 session 一個 process，所以要問「**是不是每個 session 都真的會用到**」。
  目前**沒有任何 stdio server 通過這一關**。瀏覽器與 codex 只有特定工作才需要，
  放 user scope 等於讓每個純後端 repo 的 session 都替用不到的東西付錢。
- **http**：本機不 spawn 任何 process，上面那個乘數根本不成立。但 schema 與 server 說明
  每個 session 仍要載入。`atlassian` 曾因此放 user scope，2026-09-23 改用 `twg` CLI 後退役，
  見下方〈Atlassian：改用 twg CLI〉。

> **codegraph 是這條判準的反例，已於 2026-09-07 退役。** 它當初以「跨檔查 symbol 的通用工具」
> 之名進 user scope，理由聽起來成立，但沒人量過。實際數字是**全部歷史 transcript 共 2 次呼叫**，
> 其中一次還只是 `codegraph_status`。代價則是 9 份 tool schema 每個 session 都載入。
> 教訓：「通用」是推測，呼叫次數才是證據——
> `grep -rhoE '"name":"mcp__<server>__[a-z_]+"' ~/.claude/projects | sort | uniq -c`
> 可以直接量任何一個 server 的實際使用量，別再靠感覺放行 user scope。

#### 現成可用的 MCP 清單

從 WSL 操作已登入的 Windows Chrome 時，使用 `wsl-chrome-cdp` skill。
它從 WSL 執行 Windows 端的 `playwright-cli`，經 CDP 接上 Chrome。不用 MCP，所以不佔 context；也不轉送 port；參見 [WSL 的已登入 Chrome](codex-cli.md#wsl-的已登入-chrome)。
只有 agent shell 連不到 Chrome 時，才用下方的 `chrome-devtools` 加上已驗證的 `--browser-url`。

以下都已經由 chezmoi 準備好，任何 repo 隨時可以接上——**不需要再裝任何東西**，
只差一行註冊指令。新 repo 想用什麼，先查這張表，不要自己 `npx` 或另外 `npm i -g`。

| server | 做什麼 | 現成程度 | binary 來源 |
|--------|--------|---------|------------|
| `chrome-devtools` | 驅動 Chrome：導航、抓 DOM／console／network、效能 trace | binary 已裝，待註冊 | install-02（`chrome-devtools-mcp`） |
| `agent-browser` | 較輕量的瀏覽器自動化（點擊、填表、截圖） | binary 已裝，待註冊 | install-02（`agent-browser-mcp`） |
| `codex` | 把 Codex CLI 當 MCP server，交叉詢問另一個模型 | binary 已裝，待註冊 | install-04-codex-cli（官方 installer） |

註冊指令（在該 repo 根目錄執行，選要的貼一行）：

```sh
claude mcp add --scope project chrome-devtools \
  -e CHROME_DEVTOOLS_MCP_NO_USAGE_STATISTICS=1 -- chrome-devtools-mcp
claude mcp add --scope project agent-browser -- agent-browser-mcp
claude mcp add --scope project codex -- codex mcp-server
```

幾個要知道的：

- `--scope project` 寫進 repo 根目錄的 `.mcp.json`，可 commit 給 team 共享；只想自己用就改
  `--scope local`（寫進 `~/.claude.json` 的該專案區段，不進版控）。
- 專案 scope 的 server 首次載入需要核准，記在 settings 的 `enabledMcpjsonServers`。
- **一律指向全域 binary，不要寫 `npx -y <pkg>@latest`**——理由見上面的 process 數表。
- 換新機器時這些 binary 由 `chezmoi apply` 自動補齊；repo 裡的 `.mcp.json` 跟著 git 走，兩邊會合。

清單要新增成員時，**同時改兩處**：`run_install-02-npm-tools.{sh,ps1}.tmpl` 加安裝、這張表加一列。
只加安裝沒人知道它存在；只加表格則換機器就沒有。

#### Atlassian：改用 twg CLI（2026-09-23）

Jira 與 Confluence 改走 Atlassian 官方的 Teamwork Graph CLI（`twg`）。Atlassian MCP 已從 user scope
退役：install-03 的 `RETIRED_MCP` 表會在每台機器上移除它。

**為什麼換。** 兩項實測：

| 比較 | Atlassian MCP | twg CLI |
|---|---|---|
| Jira 指令數 | 部分（沒有刪除、封存、clone、dashboard/filter 管理、自訂欄位、PR 連結） | 161 支 |
| Confluence 指令數 | 部分（沒有刪頁、發布草稿、匯出、公開連結、space 權限） | 115 支 |
| Bitbucket、JSM、Assets、Trello、admin | 沒有 | 有 |
| 開場 context | +1,075 token | 0（沒有裝 skill） |
| 載入全部工具 schema | +23,308 token | 不適用 |

量法：`claude -p` 在乾淨目錄跑空白任務，讀 API 回報的 prompt token 數，只開一樣東西。

**安裝。** `run_once_install-cli-tools.{sh,ps1}.tmpl` 用官方安裝程式裝，帶 `--skip-skills --skip-login -y`：

- **不裝 skill。** 13 個 skill 裡有 10 個會導向扣 Rovo credits 的指令，而且開場多佔 1,114 token。
  skill 內容本來就包在 binary 裡，`twg help discover-skills "<意圖>"` 可以按需讀，不用登入。
  `user-system-prompt.md` 那一行就是叫 agent 這樣做。
- **`-y` 會替使用者同意使用條款**，紀錄在 `~/.config/twg/consent.json`。無人值守安裝沒有別的方法。
- **登入代不了。** 新機器要在真的終端機跑一次 `twg login`。

**Rovo credits。** twg 有 44 支指令與 9 組旗標會扣 Rovo credits（官方標為 Enriched）。環境變數
`TWG_COMMAND_SURFACE_RESTRICTION=basic-v1` 會把它們從 CLI 裡整個移除：指令變成
`unknown command`、旗標變成 `unknown option`，`twg help` 也看不到。這由 twg 自己執行，所以對
所有 agent 與人都有效。設定位置有三處，要一起改：

- `.chezmoitemplates/shell-common/base`（bash／zsh，含 Git Bash）
- `Documents/exact__shared-profile.d/27-twg.ps1`（PowerShell）
- `dot_claude/modify_settings.json.sh.tmpl` 的 `env`（不是從 shell 啟動的 Claude Code）

單次要用完整指令：`TWG_COMMAND_SURFACE_RESTRICTION=full-v1 twg ...`。有 shell 權限的 agent
也能自己 unset 這個變數，本機沒有辦法 100% 擋住故意繞過。

扣費清單的正本在 binary 的 help 索引，每支指令都帶 `tier` 欄位：

```sh
jq -r 'select(.tier=="enriched" and .leaf==true) | .cmd' ~/.cache/twg/help-index/*.jsonl
```

#### 例外：已經在 user scope、想在特定 repo 關掉

用 `deniedMcpServers`。它**真的會讓 server 不被 spawn**，不是只把 tools 藏起來（實測 probe session 內 0 個 process）。

```json
{ "deniedMcpServers": [ { "serverName": "chrome-devtools" } ] }
```

注意兩件事：

- **它是物件陣列**（`{serverName}`／`{serverCommand}`／`{serverUrl}`），不是字串陣列。寫成字串會靜默失效。
- **deny 從所有來源聯集，且優先於 allow，因此下層無法翻案。** 寫在 `~/.claude/settings.json`
  就是全機器生效，該 repo 再加 `allowedMcpServers` 放行也沒用（實測仍是 0 個 process）。

所以 deny 是補救手段，不是設計手段：真正的解法是一開始就別把它加進 user scope。

### 模型分工：Sonnet 主 session、Haiku subagent、Opus advisor（2026-11-10）

`dot_claude/modify_settings.json.sh.tmpl` 設三個值：

| 設定 | 值 | 作用 |
|---|---|---|
| `model` | `claude-sonnet-5-5` | 主 session 與改程式用 Sonnet。 |
| `advisorModel` | `opus` | Sonnet 遇到難的決定時，呼叫 `advisor` 工具問 Opus。 |
| `env.CLAUDE_CODE_SUBAGENT_MODEL` | `haiku` | 沒指定模型的 subagent 用 Haiku。 |

注意事項：

- advisor 每次被呼叫都讀整段對話，而且不走快取。對話越長，每次呼叫越貴。
- advisor 只在 Anthropic API 上可用（Bedrock、Vertex、Foundry 不行）。設了 `DISABLE_TELEMETRY` 會關掉它。CLI 也有隱藏旗標 `claude --advisor opus`，不在 `--help` 裡。
- 刻意不設 `CLAUDE_CODE_SUBAGENT_MODEL_FORCE=1`。FORCE 會蓋掉 agent frontmatter 的 `model:`，`Plan`、`reviewer` 這類需要推理的 agent 也會變成 Haiku。
- 代價：內建 `Explore` 不看 `CLAUDE_CODE_SUBAGENT_MODEL`，仍跟主模型用 Sonnet。`claude-code-guide` 本來就用 Haiku。
- 模型優先順序（高到低）：Agent 工具呼叫時的 `model` 參數 → agent frontmatter 的 `model:` → `CLAUDE_CODE_SUBAGENT_MODEL` → 主模型。

驗證方式（新 session）：`claude -p "Reply with only your exact model ID."` 回 `claude-sonnet-5-5`；請它開一個 general-purpose subagent 回報模型，回 `claude-haiku-5-5`；問它工具清單有沒有 `advisor`，回 yes。

文件：[advisor](https://code.claude.com/docs/en/advisor)、[sub-agents](https://code.claude.com/docs/en/sub-agents)、[model-config](https://code.claude.com/docs/en/model-config)。

### Effort 等級：全域用環境變數，repo 用同名 env 蓋掉（2026-11-10）

**症狀：** 主模型換成 Sonnet 5.5 後，新 session 的 effort 變成 `medium`，
但 `~/.claude/settings.json` 明明設了 `"effortLevel": "high"`。

**原因：** user settings 的頂層 `effortLevel` 只管 Opus 5 以前的模型。
Opus 5.5 之後出的模型會忽略它，改用自己的預設（Sonnet 5.5、Opus 5.5、Haiku 5.5 都是 `medium`）。
`modelSettings.<model-id>.effortLevel` 能逐一指定，但每出一個新模型就要補一行。

**做法：** `dot_claude/modify_settings.json.sh.tmpl` 設 `env.CLAUDE_CODE_EFFORT_LEVEL = "high"`。
環境變數對所有模型有效，新模型不用再補。頂層 `effortLevel` 仍保留，給舊模型用。

**repo 想用別的等級：** 在該 repo 的 `.claude/settings.json` 設同名 env：

```json
{ "env": { "CLAUDE_CODE_EFFORT_LEVEL": "medium" } }
```

實測結果（2026-11-10）：

| 情境 | 結果 |
|---|---|
| 只有 user env 設 `high` | 新 session 與當下 session 都是 `high`。 |
| 再加 repo env 設 `medium` | repo 內的新 session 是 `medium`，當下 session 也立刻變 `medium`。 |

注意事項：

- 只在 repo 設頂層 `effortLevel`（不用 env）蓋不掉。環境變數的優先序比所有 settings 都高。
- 官方優先序（高到低）：`CLAUDE_CODE_EFFORT_LEVEL` → session 內 `/effort` 或 `/model` → `--effort` → settings → 模型預設。
  環境變數在最上面，所以 session 內 `/effort` 預期改不動。這點尚未實測。
- 文件：[model-config](https://code.claude.com/docs/en/model-config)、[settings-reference](https://code.claude.com/docs/en/settings-reference)。

### Skill Listing Budget 與 system prompt 佔用

Skill description 預算（`skillListingBudgetFraction`）與 system prompt 佔用的量測、精簡做法，見 [claude-context-budget.md](claude-context-budget.md)。

### `/config` 中被 chezmoi 同步的 UI 偏好

以下十二項寫在 `dot_claude/modify_settings.json.sh.tmpl`，目的是降低介面雜訊：

| 設定 key | 值 | `/config` 上的名稱 |
|----------|-----|-------------------|
| `spinnerTipsEnabled` | `false` | Show tips |
| `promptSuggestionEnabled` | `false` | Prompt suggestions |
| `awaySummaryEnabled` | `false` | Session recap |
| `workflowKeywordTriggerEnabled` | `false` | Ultracode keyword trigger |
| `enableArtifact` | `false` | Artifacts |
| `verbose` | `false` | Verbose output |
| `preferredNotifChannel` | `notifications_disabled` | Local notifications |
| `prefersReducedMotion` | `true` | Reduce motion |
| `enableWorkflows` | `false` | Dynamic workflows |
| `remoteControlAtStartup` | `true` | Enable Remote Control for all sessions |
| `dialogExpiry` | `never` | Dialog expiry |
| `remoteControl.shareHostProfile` | `basic` | （無對應列；僅 settings.json） |

Workflows 有三道關：`permissions.deny` 已移除 `Workflow` 工具（第一道），
`enableWorkflows = false` 關總開關（第二道），`workflowKeywordTriggerEnabled = false`
關 `ultracode` 關鍵字觸發（第三道）。後兩道是保險：將來若把 `Workflow` 移出 deny，
不會意外恢復。

`dialogExpiry = "never"`：預設 5m 會讓無人回應的遠端對話框自動解為「取消/拒絕」。
遠端操作時人常常不在螢幕前，那會讓執行結果不如預期。程式碼的「最嚴格值」對照表
也把 `never` 列為最保守選項。代價是沒人回答時 session 會一直掛著等。

`remoteControl.shareHostProfile = "basic"`：註冊時回報 OS、CPU 架構與偵測到的開發
工具，不報 MCP server 名稱（那是 `"full"`）。純描述性欄位，不影響功能：
`machine_name` / `machine_id` / `directory` / `branch` / `git_repo_url` 是分開送的，
一律照送，設 `"off"` 也認得出這台機器。

**同步不到的項目**：`copyOnSelect`、`copyFullResponse`、`respectGitignore`、`editorMode`、
`theme` 存在 `~/.claude.json`（runtime global config），不屬於 `settings.json` schema。
這些只能在每台機器用 `/config` 手動設定。

#### 字元語言對 token 的影響（次要）

Claude tokenizer 對英文較友善（~0.25 tokens/char）、對中文較不友善（~0.6-1.0 tokens/char）。同義內容英文約省 30-50% tokens。但對少量 description 來說節省 token 數通常 < 0.05% of context，遠小於拉 budget 的成本。**不建議**為了省 budget 把中文 description 強制改英文，除非寫的是長 paragraph。

### Windows 已知問題：Plugin Hook Error

Windows 上安裝的 plugin hooks（`.sh` 腳本）會因為兩個問題而失敗：

| 問題 | 原因 | 修復方式 |
|------|------|----------|
| 路徑反斜線 | `${CLAUDE_PLUGIN_ROOT}` 展開為 `C:\...`，bash 將 `\` 當跳脫字元 | 用 `cygpath` 轉換路徑 |
| CRLF 換行符 | 部分 plugin 的 `.sh` 被存為 CRLF | 用 `dos2unix` 轉為 LF |
| UTF-8 BOM | `hooks.json` 帶有 BOM (`EF BB BF`)，Claude Code 的 JSON parser 無法解析 | 移除 BOM（安裝腳本已自動處理） |

**BOM 問題細節：** PowerShell 5.x 的 `-Encoding UTF8` 會寫入帶 BOM 的 UTF-8。安裝腳本 step 11 修補 hooks.json 後，檔案會被加上 BOM，導致所有 plugin hooks 載入失敗（`JSON Parse error: Unrecognized token '﻿'`）。安裝腳本 step 13 會自動移除 BOM。Plugin 更新後需重新執行安裝腳本。

安裝腳本 `run_onchange_install-claude-plugins` 已包含自動修復步驟。如果 plugin 更新後問題復發，重新執行安裝腳本即可。

**前置需求：**
- `jq` — hook 腳本用來解析 JSON（Windows 由 `.chezmoiexternal.toml` 提供，無須手動安裝）
- `dos2unix` — 轉換換行符（Windows 由 `.chezmoiexternal.toml` 提供，無須手動安裝）

**追蹤 Issues：**
- [#21878](https://github.com/anthropics/claude-code/issues/21878) — Hook scripts fail on Windows: backslash paths
- [#22906](https://github.com/anthropics/claude-code/issues/22906) / [#22934](https://github.com/anthropics/claude-code/issues/22934) — SessionStart hook errors cause CLI freeze

待官方修復後可移除 workaround。

## ensure-openspec 腳本

按需安裝 OpenSpec CLI 並初始化當前專案。正典位置 `~/.agent/bin/ensure-openspec.sh`，
由 `dev-workflow` skill 的開場步驟以絕對路徑呼叫。

### 依賴

| 依賴 | 用途 | 備註 |
|------|------|------|
| [Node.js](https://nodejs.org/) / npm | 安裝 OpenSpec CLI (`npm install -g`) | 支援透過 [nvm](https://github.com/nvm-sh/nvm) 載入 |

### 功能

1. 檢查 OpenSpec CLI 是否已安裝，沒有則透過 npm 安裝
2. 檢查當前專案是否已 `openspec init`，沒有則執行初始化
3. 已初始化的專案會執行 `openspec update`，並以 `--tools claude,codex,antigravity` 補齊工具

### 使用方式

`dev-workflow` 會自動執行，一般不需手動觸發。要手動跑就用絕對路徑
`~/.agent/bin/ensure-openspec.sh`。

> 曾有 `/ensure-openspec` command 包裝它，已於 prune-ensure-openspec-orphans change
> 移除：該 command 以 bare 名稱呼叫，在 WSL 下命中了 `~/.local/bin` 底下的過時副本
> （`init --tools claude`，會砍掉 codex/antigravity surface）。

## Status Line

顯示效果、依賴、安裝、資料來源與 timeout 設定，見 [claude-statusline.md](claude-statusline.md)。

## Handoff 機制與 Auto-memory 索引提醒

組件、資料流、待辦清單與封存、memory 索引提醒 hook，見 [claude-handoff-memory.md](claude-handoff-memory.md)。

## Code Review 與 Arch Review

`code:review-*` 的範圍判定、守衛、reviewer agent，以及 `/code:review-architecture` 的使用與維護備註，見 [claude-review.md](claude-review.md)。
