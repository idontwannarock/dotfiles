# retired-leftovers-cleanup Specification

## Purpose
`home/.chezmoiremove` 只放會與現行行為衝突的退役目標。惰性殘留物由 repo 的 `retire-leftovers` skill 在每台機器、經使用者確認後移入垃圾桶，並記錄在機器本機的已執行清單。
## Requirements
### Requirement: `.chezmoiremove` 只收會與現行行為衝突的條目
`home/.chezmoiremove` SHALL 只列出「留著會被載入、被執行或誤導」的退役目標：與現行名稱或描述重疊的 skill 與 command、PATH 仍可到達的過時腳本、與現行規則矛盾的過時文件、仍在執行的 timer 與其 unit。惰性殘留物（資料目錄、無人呼叫的 binary、無人讀取的設定）SHALL NOT 列在這個檔案。檔頭 SHALL 以註解寫明這條判準與惰性殘留物的去處。

#### Scenario: 惰性殘留物不進 `.chezmoiremove`
- **WHEN** 退役一個工具，其設定目錄與 binary 在移除註冊後不再被任何東西讀取
- **THEN** 這些路徑被加進 `.claude/skills/retire-leftovers/reference/removals.tsv`，不加進 `home/.chezmoiremove`

#### Scenario: 與現行功能重疊的退役 skill 留在 `.chezmoiremove`
- **WHEN** 退役一個 skill，其 description 會與現行 skill 重疊地載入每個 session
- **THEN** 其部署路徑被加進 `home/.chezmoiremove`

### Requirement: `retire-leftovers` skill 以清單列出並在確認後清理惰性殘留物
repo 的 `.claude/skills/retire-leftovers/` SHALL 提供 `reference/removals.tsv`（一行一個：相對於 `$HOME` 的路徑、TAB、理由）與 `scripts/retire.sh`。`retire.sh list` SHALL 只列出：在清單內、在這台機器上存在、且未記錄於已執行清單的路徑，並顯示大小與理由，SHALL NOT 刪除任何東西。`retire.sh apply` SHALL 在沒有 `--all` 或明確路徑時拒絕執行。skill SHALL 在使用者看過清單並確認後才呼叫 `apply`。

#### Scenario: list 不改動檔案
- **WHEN** 執行 `retire.sh list`
- **THEN** 輸出只含存在於本機的清單路徑，且沒有任何檔案被移動

#### Scenario: 無參數的 apply 被拒絕
- **WHEN** 執行 `retire.sh apply` 不帶 `--all` 或路徑
- **THEN** 指令失敗，沒有任何檔案被移動

#### Scenario: 只清理指定的路徑
- **WHEN** 執行 `retire.sh apply <path>` 且清單有多個存在的路徑
- **THEN** 只有 `<path>` 被移動

### Requirement: 清理移入垃圾桶並記錄於本機的已執行清單
`apply` SHALL NOT 刪除檔案，而是移到 `~/.agent/local/retire/trash/<時間戳>/<原相對路徑>`，並在 `~/.agent/local/retire/done.tsv` 追加一行（日期、來源清單、路徑、垃圾桶路徑）。已記錄於 `done.tsv` 的路徑 SHALL NOT 再被列出。`~/.agent/local/retire/sources` SHALL 可列出額外的清單路徑，讓不屬於本 repo 的 workspace 帶自己的清單；本 repo 的清單 SHALL 永遠被讀取。這三者 SHALL NOT 由 chezmoi 管理，也 SHALL NOT 進入 public repo。

#### Scenario: 移動而非刪除
- **WHEN** `apply` 處理 `.config/starship`
- **THEN** 該目錄出現在 `trash/<時間戳>/.config/starship`，原位置不再存在，且內容完整

#### Scenario: 已記錄的路徑不再被列出
- **WHEN** 路徑已記錄於 `done.tsv`，之後又出現在原位置
- **THEN** `list` 不列出它

#### Scenario: 額外來源清單
- **WHEN** `sources` 列有另一份清單路徑
- **THEN** `list` 同時列出兩份清單內的路徑；找不到的清單在 stderr 報告，不中斷

### Requirement: `retire.sh` 拒絕不安全的路徑
`retire.sh` SHALL 略過並報告下列路徑：空字串、絕對路徑、以 `~` 開頭、含 `..` 段、含反斜線或萬用字元（`*`、`?`、`[`）、以及指向 `.agent/local/retire` 自己狀態目錄的路徑。對符號連結 SHALL 只移動連結本身，SHALL NOT 跟隨它。

#### Scenario: 路徑穿越被拒絕
- **WHEN** 清單含 `../outside/file`
- **THEN** 該行在 stderr 被報告為不安全，`$HOME` 之外的檔案不受影響

#### Scenario: Windows 的 AppData 路徑經 Git Bash 可用
- **WHEN** 在 Windows 的 Git Bash 執行，清單含 `AppData/Roaming/<名稱>`
- **THEN** 該路徑被解析到 `%USERPROFILE%\AppData\Roaming\<名稱>` 並可被移動

