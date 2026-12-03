## MODIFIED Requirements

### Requirement: Claude plugin 安裝透過 run_onchange_ 腳本
plugin 的安裝 SHALL 由 chezmoi `run_onchange_` 腳本處理，腳本內容改變時自動重新執行。所需 plugin 僅剩 official marketplace 的 slack。

已退役的 plugin SHALL NOT 被安裝，且腳本 SHALL 主動將其自既有機器移除，使移除隨 apply 傳播至所有機器，而非僅止於執行者當下那台。**僅刪除安裝那一行是不足的**：已 apply 過的機器會保留該 plugin，且 `run_update-claude-plugins` 依 `enabledPlugins` 迭代，會持續更新它。

退役清單 SHALL 以資料表形式維護（plugin id 加人類可讀的退役理由），由單一迴圈驅動 uninstall 與 cache 清理，SHALL NOT 為每個 plugin 複製一份控制流。退役清單為：

| Plugin | 退役理由 |
|---|---|
| `superpowers@claude-plugins-official` | workflow skills 已由 `~/.claude/skills/` 自家 discipline skills 取代 |
| `claude-md-management@claude-plugins-official` | 未使用 |
| `context7@claude-plugins-official` | 未使用 |
| `code-simplifier@claude-plugins-official` | 未使用；repo 曾有同名 agent，已隨 review lens 改制退役，與此 plugin 始終無關 |
| `playwright@claude-plugins-official` | 未使用 |
| `commit-commands@claude-plugins-official` | 未使用 |
| `security-guidance@claude-plugins-official` | 未使用 |
| `pr-review-toolkit@claude-plugins-official` | 未使用；repo 的 review 能力來自自家 `review-*` 指令，與此 plugin 無關 |
| `pyright-lsp@claude-plugins-official` | 未使用 |
| `jdtls-lsp@claude-plugins-official` | 未使用 |
| `claude-code-setup@claude-plugins-official` | 未使用 |
| `learning-output-style@claude-plugins-official` | output styles are served by ~/.claude/output-styles/ELI5.md; the plugin variants only fight it |
| `explanatory-output-style@claude-plugins-official` | its SessionStart hook injects 'you may exceed typical length constraints', which contradicts the ELI5 output style |
| `code-review@claude-plugins-official` | its only surface is /code-review, duplicated by the repo's own code:review-* commands |
| `elements-of-style@superpowers-marketplace` | its rules are rhetorical (Strunk) and aimed at prose someone reads for pleasure; commit messages, MR descriptions, docs and work chat are read for instruction, so CLAUDE.md/AGENTS.md section 5 now names the ASD-STE100 principles instead |
| `episodic-memory@superpowers-marketplace` | 27 recorded calls in 508 transcripts (20 search, 7 read, 1 subagent) against 2.3 GB on disk (1.1 GB plugin cache plus 1.2 GB of archive and index under ~/.config/superpowers) and a bespoke onnxruntime patch; keyword search over the raw jsonl in ~/.claude/projects/ covers what remains |

uninstall SHALL 先比對 `claude plugin list` 的快照，僅對實際已安裝者呼叫 CLI——對未安裝者盲目呼叫會噴 stderr，使 apply 輸出充滿雜訊。

cache 清理 SHALL 無條件執行，不以「本次是否 uninstall」為條件：uninstall 會清 `installed_plugins.json` 與 `enabledPlugins` 但保留 cache 目錄，因此先前已手動 uninstall、僅剩 cache 的機器仍需被清理。cache 路徑 SHALL 由 plugin id 推導為 `~/.claude/plugins/cache/<marketplace>/<id>`。`~/.claude/plugins/cache/superpowers-marketplace/` SHALL 整個目錄刪除，而非只刪推導得出的三個 plugin 目錄。

uninstall 與 cache 清除 SHALL 各自冪等，在 plugin 或 cache 不存在時靜默通過，SHALL NOT 中斷腳本後續的 MCP 步驟。

`obra/superpowers-marketplace` 的 marketplace 註冊 SHALL 移除：superpowers、episodic-memory、elements-of-style 皆已退役，已無任何消費者。移除 SHALL 排在 plugin uninstall 之後，且 SHALL 先刪 cache 目錄——marketplace 指令不清 cache。

#### Scenario: 首次 apply 自動安裝 plugins
- **WHEN** 全新機器執行 chezmoi apply
- **THEN** `run_onchange_install-03-claude-config` 執行，安裝 slack，且不安裝任何退役清單上的 plugin，也不註冊 superpowers marketplace

#### Scenario: Plugin 腳本更新時重新執行
- **WHEN** plugin 安裝腳本內容變更後執行 chezmoi apply
- **THEN** 腳本重新執行，套用最新的 plugin 設定

#### Scenario: 既有機器上主動移除所有退役 plugin
- **WHEN** 機器上任一退役清單項目仍為已安裝狀態且執行 chezmoi apply
- **THEN** 腳本逐一 uninstall，`installed_plugins.json` 與 `settings.json` 的 `enabledPlugins` 中不再有這些 plugin，且其 cache 目錄被刪除

#### Scenario: 僅剩 cache 的機器也被清理
- **WHEN** 某退役 plugin 早已被手動 uninstall，但 `~/.claude/plugins/cache/<marketplace>/<id>` 仍存在
- **THEN** cache 目錄仍被刪除（清理不以本次是否 uninstall 為條件）

#### Scenario: 已移除的機器重跑不報錯
- **WHEN** 機器上退役 plugin 早已不存在且腳本再次執行
- **THEN** 跳過 uninstall 並印出 skip，cache 清除為 no-op，腳本繼續執行後續步驟並正常結束

#### Scenario: 退役不影響 repo 自有的 review 流程
- **WHEN** `code-simplifier` 與 `pr-review-toolkit` plugin 被移除
- **THEN** `code:review-*` 指令不受影響——它們派工給 repo 自有的 `reviewer` agent，讀 `~/.agent/reference/review-lenses/` 下的 lens 檔案，兩者都不來自 plugin

#### Scenario: marketplace 隨最後一個消費者一併移除
- **WHEN** superpowers、episodic-memory、elements-of-style 皆已退役後執行 chezmoi apply
- **THEN** `~/.claude/plugins/cache/superpowers-marketplace/` 被整個刪除，`obra/superpowers-marketplace` 不再列於 `settings.json` 的 `extraKnownMarketplaces`，且腳本在該 marketplace 未註冊時印出 skip 而非報錯

#### Scenario: 退役 episodic-memory 後對話仍可查
- **WHEN** episodic-memory plugin 與 `episodic-memory-usage` skill 皆已移除
- **THEN** `~/.claude/projects/` 下的 jsonl transcript 不受影響，關鍵字查找改由 `rg` / `jq` 承擔；語意式（不記得當時用字）的查找能力 SHALL 視為已知且被接受的損失

#### Scenario: 移除後 plugin 更新迴圈不再觸及退役項目
- **WHEN** 退役 plugin 已移除後執行 chezmoi apply，`run_update-claude-plugins` 依 `enabledPlugins` 逐一更新
- **THEN** 更新清單中不含任何退役項目，apply 輸出不再出現其更新訊息
