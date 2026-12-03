## RENAMED Requirements

- FROM: `### Requirement: Runtime 安裝腳本不殘留已遷移工具的 Scoop 呼叫`
- TO: `### Requirement: Windows install 腳本不殘留已遷移工具的 Scoop 呼叫`

## MODIFIED Requirements

### Requirement: Windows install 腳本不殘留已遷移工具的 Scoop 呼叫

`home/` 下的 `run_once_install-*.ps1.tmpl` MUST NOT 包含任何已遷移工具的 `Install-ScoopPackage` / `scoop install` 呼叫（涵蓋 go / python / rustup / maven / temurin，以及 vim 遷移（`scoop-external-wave7-vim`）漏清的 orphan），以免 HEAD 自我違反本 spec（沿用 docker 遷移 `scoop-external-wave5-docker` 的教訓）。

#### Scenario: 腳本無殘留 scoop 安裝行
- **WHEN** grep `home/run_once_install-*.ps1.tmpl`
- **THEN** 無 `Install-ScoopPackage "vim"`，亦無 go124 / python / rustup / maven3 / temurin 的 scoop install 行
