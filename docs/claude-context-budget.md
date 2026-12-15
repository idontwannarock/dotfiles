# Claude Code 的 context 用量

Skill description 預算與 system prompt 佔用的量測與精簡做法。從 [claude-code.md](claude-code.md) 搬出，內文不變。

### Skill Listing Budget（CC 2.x）

Claude Code 2.x 開始強制 `skillListingBudgetFraction`（預設 1%），超過時 skill description 會被截斷，`/doctor` 顯示警告：

> Skill listing will be truncated. N descriptions dropped (full descriptions kept for most-used skills) (X.X%/1% of context)

**Budget 是 token-based**（不是 char-based）。1% of 1M context = 10K tokens。每個啟用的 skill 的 description 都會占 budget；commands 在 default 設定下也會占（因為 model-invocable）。

#### 哪些東西占 budget

| 類型 | 預設行為 | 占 budget? |
|------|---------|------------|
| Skill | model-invocable（必須） | ✅ |
| Command 無 frontmatter flag | model-invocable | ✅ |
| Command 帶 `disable-model-invocation: true` | 只能 user 手打 `/name` | ❌ |
| Skill 帶 `user-invocable: false` | 從 `/` menu 隱藏，但仍 model-invocable | ✅（這個 flag 不省 budget） |

#### 三種應對

1. **砍重複/不用的 skill**：對於 wrapper skill（歷史例:曾有 `sp:tdd` 包 `superpowers:test-driven-development`,與現在的自家 `tdd` skill 無關）直接刪。對於 plugin 整包不用就 disable。
2. **Skill → Command + `disable-model-invocation: true`**：轉換後 description 不再進 system prompt，直接從 budget 移除。例如 `/worklog-daily`、`/worklog-team-status`。這是 budget 的機制，不是選擇的理由——哪些能力該做成 command，依 `context/` 的判斷依據決定。
3. **拉 budget**（兜底）：在 `dot_claude/modify_settings.json.sh.tmpl` 加 `.skillListingBudgetFraction = 0.02`（2%）。每 turn 多 ~5K input tokens，1M context 上完全無感。

#### 跨工具共用（Codex）skill 轉 command 的 chezmoitemplate 拆分

Codex CLI 沒有 command 概念，只有 skill。要讓「Claude 這邊轉 command 但 Codex 那邊維持 skill」，body 仍能共用 chezmoitemplate：

1. `.chezmoitemplates/skills/<name>.md` 拿掉 frontmatter，只留 markdown body
2. `dot_codex/skills/<name>/SKILL.md.tmpl` 加 skill frontmatter（`name:` + `description:`）後 `{{ template ... -}}`
3. `dot_claude/commands/<name>.md.tmpl` 加 command frontmatter（`description:`；是否加 `disable-model-invocation: true` 依 `context/principles.md` 的可逆性判準決定，**不要沿用鄰近檔案的寫法當預設**）後 `{{ template ... -}}`
4. 刪 `dot_claude/skills/<name>/`（chezmoi 不會自動清 deployed orphan，需手動 `rm -rf ~/.claude/skills/<name>`）

實例：`handoff`、`worklog-daily`、`worklog-team-status` 走這個模式（commit `7a555e8` / 2026-05-06）。

### System prompt 佔用與精簡（2026-09-03 實測）

`/context` 把開場佔用拆成 System prompt／System tools／Skills／Memory files 幾塊。
精簡前 27.3K/200K，**最大一塊是 System tools 的 15.3K**——不是 skill，也不是 CLAUDE.md。

#### 量測方法

估不準，要量。跑一次無害的 headless session，讀 API 回報的真實數字：

```bash
claude -p "say ok $RANDOM" --output-format json --settings /tmp/probe.json \
  | jq '.usage | .cache_creation_input_tokens + .cache_read_input_tokens'
```

**`cache_creation` 與 `cache_read` 必須相加。** 只看其中一個會被 prompt cache 誤導——
第二次跑同樣設定時 creation 幾乎歸零，看起來像「省了 2 萬」，其實只是命中快取。
`$RANDOM` 是為了讓每次的 user message 不同，避免整段命中。

#### 旋鈕一：`permissions.deny` 會剝掉工具 schema

deny 不只是執行期攔截，**它會把該工具的完整說明從 system prompt 移除**。

| 設定 | prompt tokens |
|------|---------------|
| baseline | 29,135 |
| deny `Workflow` 一個 | 21,029 |
| deny 當時四個 | **18,513** |

`Workflow` 一個工具就佔 ~8,100 token。四個合計省 10,622。

`ListAgents` 在 2026-10-28 加入 deny。原本不 deny 的唯一理由是 `coordinate` skill 的艦隊定址，而 `coordinate` 同一天退役了。

| 設定 | prompt tokens |
|------|---------------|
| deny 四個 | 24,352 |
| deny 四個 ＋ `ListAgents` | 23,948 |

省 404 token（兩次量測結果相同）。deny 之後 `Agent` 與 `SendMessage` 仍在，仍可傳訊息給自己開的子 agent。少掉的只有「列出這台機器上其他 Claude session」。herdr 與 Ghostex 透過 Bash 執行 CLI，不經過 `ListAgents`，所以 `agent-mux` 不受影響。

> settings.json 放頂層 `"tools": [...]` **會被忽略**（實測 29,134，與 baseline 相同）。
> CLI 的 `--tools` 旗標有效，但那要改啟動方式，不如用 `deny`。

#### 旋鈕二：`skillOverrides`

已被 `skillOverrides` 關掉的 skill **不會**出現在 system prompt，也不占 listing budget。
現行 13 個 off 的判準是使用次數，不是「看起來沒用」：

```bash
find ~/.claude/projects -name '*.jsonl' -print0 \
  | xargs -0 grep -hoE '"skill":"[^"]+"' | sed 's/"skill":"//;s/"//' \
  | sort | uniq -c | sort -rn
```

508 份 transcript 的統計裡，自家 `code:review-*` 合計 61 次、內建 `code-review` 0 次，
所以內建那支關掉、自家的留著。兩張表都在 `dot_claude/modify_settings.json.sh.tmpl`。

#### 旋鈕三：`enableArtifact`

`enableArtifact = false` 讓 Artifact 工具不可用，預期同樣會把它的 schema 從 system prompt 移除。
**尚未用旋鈕一的方法實測過 token 差額**，暫列為推論。
差別是 Artifact 有專屬的設定 key，不必動 `permissions.deny`。

### 字元語言對 token 的影響（次要）

Claude tokenizer 對英文較友善（~0.25 tokens/char）、對中文較不友善（~0.6-1.0 tokens/char）。同義內容英文約省 30-50% tokens。但對少量 description 來說節省 token 數通常 < 0.05% of context，遠小於拉 budget 的成本。**不建議**為了省 budget 把中文 description 強制改英文，除非寫的是長 paragraph。
