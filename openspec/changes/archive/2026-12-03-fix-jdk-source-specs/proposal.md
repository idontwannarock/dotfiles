## Why

兩份 spec 仍描述已改變的 JDK 安裝方式。#184(ff5625c)把 Go 與五個 JDK 從 chezmoi external 搬到 `run_install-00-opt-archives.ps1.tmpl`，並刪除 `clear-readonly-externals` 腳本。

另外，`openspec/changes/archive/` 裡有 15 個 capability 沒有現行 spec。它們是已退役或已搬走的功能，需要一段說明，避免被誤認為遺漏。

## What Changes

- `windows-toolchain-provisioning`：JDK 的來源改為 `run_install-00-opt-archives.ps1.tmpl`；Maven 仍由 external 提供。
- `chezmoi-apply-resilience`：移除「JDK external 唯讀檔」要求，並改寫 Purpose。
- `README.md`、`context/principles.md`：修正 JDK 來源的敘述。
- `openspec/changes/archive/README.md`：記錄 15 個沒有現行 spec 的 capability 與原因。

## Capabilities

### New Capabilities

無。

### Modified Capabilities

- `windows-toolchain-provisioning`：JDK 安裝來源。
- `chezmoi-apply-resilience`：移除過期要求。

## Impact

只改 spec 與文件。不改任何會被 render 或執行的程式。
