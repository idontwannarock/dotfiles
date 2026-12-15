## Why

`pickup` 的 `Close out` 對每條 next step 只有「達成」與「未達成」兩種狀態。pickup 途中方向改變時，部分或全部 step 不再適用，卻不會變成「達成」，於是被讀成「未達成」：skill 規定此時不得提及封存，handoff 永遠留在 `~/.agent/handoffs/<repo-slug>/`。

2026-12-15 量測：開著 235 份、已封存 262 份。其中有多少是轉向殘留，未確認。

同日一併量測 `handoff` 範本（308 份標準檔）：

- `Recent commits` 出現在 147 份、`This session diff` 在 85 份，與 skill 自己的 Anti-patterns（不得內嵌 SHA 或 diff）互相矛盾，且寫完即過期。
- 標準檔行數中位數 59–65，83% 超過 `≤ 50` 目標；最新與最舊各 40 份的中位數沒有差別，目標與實況脫節。

## What Changes

- `pickup` `Close out`：next step 分三態 —— 達成（附證據）、不再適用（只有使用者能宣告）、未完成。全數達成或不再適用才提議封存。
- 「不再適用」只在使用者於 session 中明講、或回答封存提問時指名該條才成立；agent 不得由主題偏移推斷。常設指示只取代提問，不使任何一條變成不再適用。
- 方向改變仍有未完成項時，`pickup` 問一次哪些仍適用；此時不提封存。
- 轉向本身（改了什麼、為什麼）是裁決，`mv` 前先寫進 memory。
- `handoff` 步驟 2c：使用者已明講前任剩餘 step 不再適用時，新檔標 `succession` 並寫入時歸檔前任；沒有這句話，換題仍是 `task`。
- `handoff` 範本：拿掉 `Recent commits`、`This session diff` 兩行與 `Gather` 中對應的 `git log -3`、`git diff --shortstat`；行數目標 `≤ 50` 改 `≤ 60`。

無 BREAKING：既有的「不得自行判定完成」「不得 `rm`」「不及於鄰居」「落點取自解析來源」全部保留。

## Capabilities

### Modified Capabilities

- `session-handoff`：`pickup 完成後提議封存`。

## Impact

- `home/.chezmoitemplates/skills/pickup.md`、`home/.chezmoitemplates/skills/handoff.md`（Claude 與 Codex 共用，render 後兩邊同步）。
- `docs/claude-handoff-memory.md`。
- `openspec/specs/session-handoff/spec.md`（archive 時同步）。
- 不處理現有 235 份：要逐份讀 `## Next steps` 才能分類，另案。
