## REMOVED Requirements

### Requirement: JDK external 寫出的唯讀檔案 SHALL 於 apply 前解除唯讀

**Reason**: `run_onchange_before_clear-readonly-externals.ps1.tmpl` 已於 ff5625c(#184)刪除。JDK 不再是 chezmoi external archive,chezmoi 不再寫入 `~/.local/opt/jdk-*`,因此不會被唯讀檔擋住。

**Migration**: JDK 由 `run_install-00-opt-archives.ps1.tmpl` 安裝並以 `Remove-Item -Force` 整個目錄重裝。規則見 `windows-toolchain-provisioning`。
