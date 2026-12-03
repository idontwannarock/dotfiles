# pwsh-msi-provisioning Specification

## Purpose
規範 Windows 上 Store/MSIX 版 pwsh 的處置:偵測並警告但不自動修復;提供使用者手動提權執行的 MSI 切換 helper;切換流程不納入 `chezmoi apply`。
## Requirements
### Requirement: 偵測 Store/MSIX pwsh 並警告（不自動修復）

系統 SHALL 在 Windows 的 `chezmoi apply` 期間，以一支 Windows-only run script 偵測當前 pwsh 是否為 Store/MSIX build —— 判斷依據為「執行中的 pwsh `$PSHOME` 路徑含 `WindowsApps`」或「`Get-AppxPackage Microsoft.PowerShell` 存在」。偵測為 MSIX 時 SHALL 以 `Log-Warn` 印出切換到 MSI 的修復指引（指向 helper），且 MUST NOT 自動執行任何 Appx 移除或 MSI 安裝。偵測非 MSIX 時 SHALL 靜默通過。非 Windows SHALL 不執行此偵測。

#### Scenario: MSIX 機器在 apply 時收到警告

- **WHEN** 機器上的 pwsh 為 Store/MSIX build，執行 `chezmoi apply`
- **THEN** 出現指向 `switch-pwsh-to-msi.ps1` 的 `Log-Warn`，且未移除或安裝任何套件

#### Scenario: MSI 機器 apply 時無警告

- **WHEN** 機器上的 pwsh 已是 `Program Files\PowerShell\7` 的 MSI 版且無殘留 MSIX，執行 `chezmoi apply`
- **THEN** 偵測靜默通過，無 warning、無任何動作

#### Scenario: 非 Windows 不觸發

- **WHEN** 在 macOS / Linux 執行 `chezmoi apply`
- **THEN** 此偵測不執行（no-op）

### Requirement: 提供使用者手動提權執行的 MSI 切換 helper

系統 SHALL 透過 chezmoi 部署一支 helper 到 `~/.local/bin/switch-pwsh-to-msi.ps1`（Windows-only），供使用者以系統管理員手動執行。該 helper SHALL：(1) 未提權時中止並提示需以 admin 執行；(2) 從 GitHub PowerShell releases 取得 MSI：在所有穩定版（非 prerelease、非 draft）中，選出「含 `PowerShell-<ver>-win-x64.msi` asset」且版本號最高的 release，並下載該 MSI；(3) 驗證下載 MSI 的 Authenticode 簽章為有效且簽署者為 Microsoft；(4) 以 `msiexec /i ... /qn` 安裝；(5) 移除 per-user 與 provisioned 的 `Microsoft.PowerShell` MSIX；(6) 驗證 `C:\Program Files\PowerShell\7\pwsh.exe` 存在。下載、簽章驗證與安裝任一步失敗 SHALL 明確報錯而非靜默繼續。移除 MSIX 屬 best-effort：移除步驟的錯誤不中止 helper。最後的驗證步驟確認 MSI 版 pwsh 存在，不確認 MSIX 已移除。當選到的版本低於最新穩定版時，helper SHALL 印出說明：最新穩定版沒有 MSI，所以改裝所選版本。若沒有任何穩定版含 MSI，helper SHALL 在移除任何 MSIX 之前中止並報錯。

#### Scenario: 提權執行完成切換

- **WHEN** 使用者以 admin 在有 MSIX pwsh 的機器執行 helper
- **THEN** MSIX 被移除、MSI 安裝到 `C:\Program Files\PowerShell\7`、`pwsh` 回報 7.x

#### Scenario: 非提權拒絕執行

- **WHEN** 在未提權的 session 執行 helper
- **THEN** helper 中止並提示需 admin，未做任何移除或安裝

#### Scenario: 簽章不符時拒裝

- **WHEN** 下載的 MSI Authenticode 簽章無效或簽署者非 Microsoft
- **THEN** helper 中止、不執行 `msiexec` 安裝

#### Scenario: 最新穩定版沒有 MSI 時改選較舊的有 MSI 版本

- **WHEN** 最新穩定版 release（例如 v7.7.0）沒有 `win-x64.msi` asset，而 v7.6.10 有
- **THEN** helper 選擇 v7.6.10 的 MSI，並印出說明「最新穩定版沒有 MSI，改裝 7.6.10」

#### Scenario: 版本號以數字比較而非字串比較

- **WHEN** 含 MSI 的穩定版有 v7.6.9 與 v7.6.10
- **THEN** helper 選擇 v7.6.10

#### Scenario: 略過 prerelease 與 draft

- **WHEN** 版本號最高的含 MSI release 是 prerelease 或 draft
- **THEN** helper 不選它，改選版本號最高的穩定版含 MSI release

#### Scenario: 沒有任何含 MSI 的穩定版時不動現有安裝

- **WHEN** 所有穩定版 release 都沒有 `win-x64.msi` asset
- **THEN** helper 報錯中止，且未移除 MSIX、未執行 `msiexec`

### Requirement: 切換流程不納入 chezmoi apply 自動執行

MSIX→MSI 的切換 MUST NOT 由 `chezmoi apply` 自動執行。apply 期間僅允許「偵測-警告」（不提權、不破壞）；實際的 Appx 移除與 MSI 安裝 MUST 由使用者手動觸發 helper。理由：MSI 安裝需 elevation（互動 UAC，破壞無人值守）、流程具破壞性（中途失敗會讓 pwsh 缺席），且 pwsh 之於 `.ps1` 有 chicken-and-egg（chezmoi 用 pwsh 跑 `.ps1`）。

#### Scenario: apply 不自動切換

- **WHEN** `chezmoi apply` 在 MSIX 機器上執行
- **THEN** 不發生任何 Appx 移除或 `msiexec` pwsh 安裝（僅 warning）

#### Scenario: run script 不呼叫切換動作

- **WHEN** 檢視所有 run script
- **THEN** 無任何 run script 呼叫 switch helper、`Remove-AppxPackage` 或以 `msiexec` 安裝 pwsh

