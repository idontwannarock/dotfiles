## Context

`createnewlog` 最後一步是 `gh run watch <id> --exit-status`。這個指令有兩種非零退出：run 本身失敗，或 `gh` 呼叫 GitHub API 失敗（例如 `HTTP 502`）。函式目前把兩者都當成 run 失敗。2026-12-04 的 run `47238274818` 實際成功，卻因 jobs API 502 被回報失敗。

## Goals / Non-Goals

**Goals:**
- 區分「run 失敗」與「API 暫時出錯」。
- API 暫時出錯時自動重試，不讓使用者手動確認。
- 失敗訊息附 run URL。
- PowerShell 與 POSIX 版行為一致。

**Non-Goals:**
- 不改觸發 workflow 與取得 run ID 的流程。
- 不重試 `gh workflow run`：重試可能觸發兩次 workflow。
- 不改 GitHub 端的 workflow。

## Decisions

**D1：`gh run watch` 非零時，用 `gh run view --json status,conclusion` 判斷 run 實際狀態。**
- `completed` + `success` → 成功。
- `completed` + 其他 → 失敗，沿用 `gh run watch` 的退出碼。
- 其他情況（未完成，或 `gh run view` 失敗）→ 等 5 秒，重新 `gh run watch`。
- 替代方案：不看 run 狀態，直接重試 `gh run watch`。放棄原因：run 真的失敗時會重印 job 清單，並多打 API；run 已成功但最後一次 `watch` 又遇到 502 時仍會誤報失敗。

**D2：最多 120 次、間隔 5 秒（約 10 分鐘）。**
- 2026-12-04 的 run `47238274818` 延遲約 5 分鐘（00:44:07–00:49:07），期間 jobs API 持續回 502，`gh run watch` 每次約 1 秒就失敗。
- 只重試 3 次（約 15 秒）涵蓋不了這段延遲，所以上限依實際延遲訂為約 10 分鐘。
- 120 次後仍無法確認 run 已完成，錯誤訊息附 run URL，使用者可自行確認。
- 不做指數退避或可設定的次數：單一使用者、單一用途，不需要。

**D3：失敗訊息附 `https://github.com/idontwannarock/worklogs/actions/runs/<id>`。**
- repo 名稱沿用函式內已 hardcode 的 `$repo`，不新增設定。

## Risks / Trade-offs

- [GitHub 延遲超過重試涵蓋的時間] → 3 次後以非零退出並附 run URL，使用者人工確認。
- [`gh run view` 的 `conclusion` 欄位在未完成時為空字串] → 判斷條件同時檢查 `status`，空 `conclusion` 一律走重試分支。
- [PowerShell 與 bash 實作分歧] → 兩版用同一組判斷順序，spec 的 Scenario 逐項對照。
