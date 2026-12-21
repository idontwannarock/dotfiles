# Claude Code 的模型分工與 effort

主 session、subagent、advisor 用哪個模型，以及 effort 等級怎麼設。從 [claude-code.md](claude-code.md) 搬出，內文不變。

### 模型分工：Opus 主 session、Haiku subagent、Fable advisor（2026-12-21）

`dot_claude/modify_settings.json.sh.tmpl` 設三個值：

| 設定 | 值 | 作用 |
|---|---|---|
| `model` | `claude-opus-5-5` | 主 session 與改程式用 Opus。 |
| `advisorModel` | `fable` | Opus 遇到難的決定時，呼叫 `advisor` 工具問 Fable。 |
| `env.CLAUDE_CODE_SUBAGENT_MODEL` | `haiku` | 沒指定模型的 subagent 用 Haiku。 |

2026-12-21 起 Claude Code 通知：advisor 已棄用，1 月 5 日關閉，官方建議用 `/model` 選一個強模型。
advisor 關閉前保留 `advisorModel = fable`。關閉後必須刪掉 `modify_settings.json.sh.tmpl` 的 `.advisorModel` 那一行，並刪掉本節的 advisor 列與相關注意事項。
advisor 官方文件目前（2026-12-21）仍把它列為現行功能，關閉日期以 Claude Code 內的通知為準。

注意事項：

- advisor 每次被呼叫都讀整段對話，而且不走快取。對話越長，每次呼叫越貴。
- advisor 的模型等級必須不低於主模型，否則 Claude Code 不掛上它。Fable 高於 Opus，符合條件。
- advisor 只在 Anthropic API 上可用（Bedrock、Vertex、Foundry 不行）。設了 `DISABLE_TELEMETRY` 會關掉它。CLI 也有隱藏旗標 `claude --advisor opus`，不在 `--help` 裡。
- 刻意不設 `CLAUDE_CODE_SUBAGENT_MODEL_FORCE=1`。FORCE 會蓋掉 agent frontmatter 的 `model:`，`Plan`、`reviewer` 這類需要推理的 agent 也會變成 Haiku。
- 代價：內建 `Explore` 不看 `CLAUDE_CODE_SUBAGENT_MODEL`，仍跟主模型用 Opus。`claude-code-guide` 本來就用 Haiku。
- 模型優先順序（高到低）：Agent 工具呼叫時的 `model` 參數 → agent frontmatter 的 `model:` → `CLAUDE_CODE_SUBAGENT_MODEL` → 主模型。

驗證方式（新 session）：`claude -p "Reply with only your exact model ID."` 回 `claude-opus-5-5`；請它開一個 general-purpose subagent 回報模型，回 `claude-haiku-5-5`；問它工具清單有沒有 `advisor`，回 yes。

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
