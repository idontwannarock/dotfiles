# Claude Code 的 MCP server

MCP server 的成本、scope 與哪些 server 放在哪一層。從 [claude-code.md](claude-code.md) 搬出，內文不變。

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
