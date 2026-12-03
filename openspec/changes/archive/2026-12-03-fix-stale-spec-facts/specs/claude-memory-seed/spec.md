## MODIFIED Requirements

### Requirement: git repo 偵測與 path-slug 目標推導

`claude-memory-seed` SHALL 對**任何具 toplevel 的 git repo,以及任何非 git 的專案目錄**生效。

推導 SHALL 明確區分兩個獨立概念:

| 概念 | git repo | 非 git |
|------|---------|--------|
| **id 錨點** `id_root` | `dirname(realpath(git rev-parse --git-common-dir))` | `CLAUDE_PROJECT_DIR`,未設時為 cwd |
| **設定落點** `settings_root` | `git rev-parse --show-toplevel` | `CLAUDE_PROJECT_DIR`,未設時為 cwd |

兩者 SHALL 以 `cd -P` 正規化為 physical path,使 symlink 過來的專案目錄與其實體路徑解析到
同一 `<id>`。

目標 `autoMemoryDirectory` 值 SHALL 為 `~/.agent/memory/<id>`,其中
`<id> = slug(id_root)`,slug 為把絕對路徑的 `/` 換成 `-`。slug 規則 SHALL NOT 因本需求而
改變。

因 git repo 的 `id_root` 為 `dirname(common-dir)`(即主 checkout),同一 repo 的所有 worktree SHALL 解析到同一 `<id>`;而 `settings_root` 為各
worktree 自身的 toplevel,故每個 worktree SHALL 各自持有指向同一 `<id>` 的
`settings.local.json`。不同路徑的專案 SHALL 解析到不同 `<id>`。

#### Scenario: 一般 repo 主 checkout 推導路徑 slug

- **WHEN** cwd 為一般 repo(common-dir 為 `<repo>/.git`),執行 `claude-memory-seed where`
- **THEN** 印出 `~/.agent/memory/<slug(<repo> 絕對路徑)>`

#### Scenario: 同 repo 的 worktree 解析到同一 id

- **WHEN** 在同一 repo 的主 checkout 與其 linked worktree 各執行 `claude-memory-seed where`
- **THEN** 兩者印出的目標路徑相同(皆以主 checkout 路徑 slug 為 `<id>`)

#### Scenario: worktree 的設定寫在自己的 toplevel

- **WHEN** 於 linked worktree 執行 apply
- **THEN** 寫入的是**該 worktree** 的 `.claude/settings.local.json`(非主 checkout 的),
  其 `autoMemoryDirectory` 值為共享的 `~/.agent/memory/<id>`

#### Scenario: 非 git 專案目錄以自身為錨點

- **WHEN** cwd 為非 git 的專案目錄(如 `/home/u/devops/livekit`),執行 apply
- **THEN** `<id>` 為該目錄絕對路徑的 slug,且 `.claude/settings.local.json` 寫在該目錄下

#### Scenario: 非 git 時優先採用 CLAUDE_PROJECT_DIR

- **WHEN** 於非 git 目錄的**子目錄**執行 apply,且 `CLAUDE_PROJECT_DIR` 指向專案根
- **THEN** `<id>` 依 `CLAUDE_PROJECT_DIR` 推導,而非依 cwd

#### Scenario: CLAUDE_PROJECT_DIR 未設時 fallback 到 cwd

- **WHEN** 於非 git 目錄執行 apply 且 `CLAUDE_PROJECT_DIR` 未設定
- **THEN** 以 cwd 為錨點,不因缺少該變數而失敗或 no-op

#### Scenario: symlink 專案目錄正規化到實體路徑

- **WHEN** 經由 symlink 進入某非 git 專案目錄執行 apply
- **THEN** `<id>` 依 physical path 推導,與直接進入實體路徑執行的結果相同
