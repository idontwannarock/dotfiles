## Why

`home/.chezmoiremove` 有 85 條，每條都要永遠留著，因為無法得知別台機器是否已 apply。其中一部分只是惰性殘留物（資料目錄、無人呼叫的 binary），留著或刪掉都不影響行為。

## What Changes

- `home/.chezmoiremove` 只留會與現行行為衝突的 61 條；24 條惰性殘留物移到新 skill 的清單。檔頭寫明判準。
- 新增專案層級 skill `.claude/skills/retire-leftovers/`：`reference/removals.tsv`、`scripts/retire.sh`、`SKILL.md`。`list` 只列出，`apply` 移入垃圾桶。
- 每台機器的 `~/.agent/local/retire/{sources,done.tsv,trash/}` 記錄額外清單、已執行的移動與垃圾桶。
- `tests/retire-leftovers.test.sh` 測 `retire.sh`。
- `chezmoi-author` 的退役段補一句判準。

## Capabilities

### New Capabilities

- `retired-leftovers-cleanup`：`.chezmoiremove` 的收錄判準，與清理惰性殘留物的 skill。

### Modified Capabilities

- `claude-config`：退役的 hook script 與設定目錄改列入 skill 的清單，不再要求列在 `.chezmoiremove`。
- `tool-dependencies`：gpg 的 `gpg-cache-warm`、`pinentry-timeout`、`gopass.exe` 改列入 skill 的清單。

## Impact

- 沒有部署行為改變：被移出的 24 條在已 apply 的機器上仍在原處，直到在該機器跑 skill。
- 新機器 apply 後不會有這 24 條，所以不需清理。
- 已在 Windows 的 Git Bash 實測 `AppData/...` 路徑（`$HOME` 為 `/c/Users/<名稱>`）。
