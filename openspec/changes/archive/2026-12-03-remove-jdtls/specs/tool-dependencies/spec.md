## REMOVED Requirements

### Requirement: jdtls 套件本體在 Windows 上由 chezmoi-external 整包安裝

**Reason**: jdtls 整串移除。Windows 上的 `.chezmoiexternal.toml` external（`~/.local/opt/jdtls`）已刪除，`home/.chezmoiremove` 列名清除既有部署。

### Requirement: jdtls wrapper Windows 分支指向 off-scoop 安裝並以 uv-managed Python 執行

**Reason**: `dot_local/bin/jdtls` wrapper 已刪除。沒有其他呼叫者（Claude Code 的 jdtls-lsp plugin 已退役）。

### Requirement: Windows-native jdtls.cmd shim 供 PATHEXT 解析的呼叫者

**Reason**: `dot_local/bin/jdtls.cmd` 已刪除。它只是 bash wrapper 的 PATHEXT 對應物，兩者同時移除。

### Requirement: jdtls wrapper Windows 分支的 JDK 來源改為 JAVA_HOME / ~/.local/opt

**Reason**: jdtls wrapper 已刪除，其 JDK 選擇邏輯不再有執行者。JDK 本身仍由 `.chezmoiexternal.toml` 與 `22-use-java.ps1` 提供，不受影響。

### Requirement: Windows 上 jdtls 不再經由 Scoop

**Reason**: jdtls 已不存在，「不經由 Scoop 安裝 jdtls」的要求失去對象。Scoop 清理腳本仍會卸載殘留的 jdtls（見 "Scoop 清理腳本" 要求），那是另一件事，保留。

### Requirement: jdtls 不再由 install-03 經 Scoop 安裝（補修 Wave 11）

**Reason**: install-03 已不安裝任何 jdtls（Windows 不再 `scoop install`，Linux 不再下載 Eclipse snapshot）。此要求失去對象。
