## MODIFIED Requirements

### Requirement: Runtime 安裝腳本不殘留已遷移工具的 Scoop 呼叫

`run_once_install-01-runtimes.ps1.tmpl` MUST NOT 包含任何已遷移工具的 `Install-ScoopPackage` / `scoop install` 呼叫（涵蓋 go / python / rustup / maven / temurin，以及 vim 遷移（`scoop-external-wave7-vim`）漏清的 orphan），以免 HEAD 自我違反本 spec（沿用 docker 遷移 `scoop-external-wave5-docker` 的教訓）。

#### Scenario: 腳本無殘留 scoop 安裝行
- **WHEN** grep `run_once_install-01-runtimes.ps1.tmpl`
- **THEN** 無 `Install-ScoopPackage "vim"`，亦無 go124 / python / rustup / maven3 / temurin 的 scoop install 行（僅保留指向 external 的 pointer comment）

### Requirement: Migration 冪等

`run_once_after_migrate-scoop-wave10-toolchain.ps1.tmpl` SHALL 冪等：重複執行不報錯、不重複破壞已遷移狀態，並 guard 等待 external binary 先落地後才執行 scoop uninstall 與 env 接線。

#### Scenario: 重跑不爆
- **WHEN** migration script 連續執行兩次
- **THEN** 第二次為 no-op（已 uninstall 的 package 跳過、env 已設則跳過），exit code 0
