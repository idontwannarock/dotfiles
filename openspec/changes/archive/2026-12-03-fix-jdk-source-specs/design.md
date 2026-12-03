## Context

這是事實修正，不是新設計。

## Decisions

- 對照現況：JDK pin 在 `run_install-00-opt-archives.ps1.tmpl`，sentinel 邏輯在該檔標頭。Maven pin 仍在 `.chezmoiexternal.toml`。
- 新增兩個場景描述 sentinel 行為，內容來自該檔標頭的三行表格。
- 15 個沒有 spec 的 capability 不補 spec，只在 archive README 記錄。
