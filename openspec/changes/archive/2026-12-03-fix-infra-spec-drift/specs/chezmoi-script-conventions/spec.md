## MODIFIED Requirements

### Requirement: run_* 腳本 SHALL 印出起始與結束 banner

每支部署到 chezmoi source root 的 `run_*` 腳本 SHALL 在開始時印出一行起始 banner、結束時印出一行結束 banner。兩者的標題文字 SHALL 來自單一來源（起始時記錄、結束時取用），使起訖標題在結構上不可能不一致。

結束 banner SHALL 標示執行結果（成功或失敗與其 exit code）與耗時（秒）。

`modify_*` 腳本 SHALL NOT 適用本需求 —— 其 stdout 即為目標檔案內容，額外輸出會污染檔案。

#### Scenario: 正常執行印出成對 banner
- **WHEN** 任一 `run_*` 腳本完整執行至結尾
- **THEN** 輸出的第一行為 `=== BEGIN <title> ===`，最後一行為 `=== END <title> (ok, <elapsed>s) ===`，兩處 `<title>` 逐字相同

#### Scenario: 早退路徑仍印出結束 banner
- **WHEN** 腳本因冪等守衛命中而提前結束（bash `exit 0` / PowerShell `return`）
- **THEN** 仍印出 `=== END <title> (ok, <elapsed>s) ===`，輸出不會看起來像被截斷

#### Scenario: 失敗時結束 banner 標示 exit code
- **WHEN** bash 腳本在 `set -e` 下因命令失敗而中止，exit code 為 N（N ≠ 0）
- **THEN** 印出 `=== END <title> (FAILED rc=N, <elapsed>s) ===`

#### Scenario: modify_ 腳本不含 banner
- **WHEN** 檢查任一 `modify_*` 腳本
- **THEN** 該腳本不呼叫任何 banner 輸出，stdout 僅含目標檔案內容

### Requirement: 腳本段落 SHALL 於 runtime 印出其目的

腳本內每個邏輯段落 SHALL 於 verbose 模式（`DOTFILES_LOG_VERBOSE=1`）執行時印出一行說明該段落**目的**的訊息，而非僅以原始碼註解標示。預設（未設定 `DOTFILES_LOG_VERBOSE`）時段落目的不印出。目的描述 SHALL 說明「這段在做什麼／為什麼」，而非僅給出段落編號或代號。

#### Scenario: 段落目的出現在 apply 輸出
- **WHEN** `DOTFILES_LOG_VERBOSE=1 chezmoi apply` 執行一支含多個段落的腳本
- **THEN** 每個段落開始時輸出一行 `--- <purpose>`，使讀者不看原始碼即可知道當前進度

#### Scenario: 預設 apply 不印出段落目的
- **WHEN** `chezmoi apply` 執行一支含多個段落的腳本，且未設定 `DOTFILES_LOG_VERBOSE`
- **THEN** 輸出不含 `--- <purpose>` 行

#### Scenario: 目的描述不是代號
- **WHEN** 檢查段落輸出內容
- **THEN** 輸出為可讀的目的敘述（例：`--- 移除 docker：CLI 已改由 chezmoi-external 提供`），而非 `--- (2)` 或 `--- section 2` 這類代號

### Requirement: 重複邏輯 SHALL 抽為 .chezmoitemplates/scripts/ fragment

同一 interpreter 內出現 2 次以上的相同邏輯 SHALL 抽取為 `home/.chezmoitemplates/scripts/` 下的 fragment，並由各腳本以 `{{ template }}` 引用。fragment 檔名 SHALL 以副檔名標示其 interpreter（`.sh` / `.ps1`），使同名雙版本可並存；只有單一 interpreter 版本的 fragment 可不帶副檔名（例如 `scripts/load-nvm`、`scripts/load-sdkman`）。

#### Scenario: 冪等安裝守衛不重複定義
- **WHEN** 檢查所有 `run_*.sh.tmpl` 腳本
- **THEN** npm 全域套件的冪等安裝守衛僅在 `scripts/npm-install.sh` 定義一次，各腳本以 `{{ template }}` 引用

#### Scenario: fragment 檔名帶 interpreter 副檔名
- **WHEN** 同一功能需要 bash 與 PowerShell 兩版
- **THEN** 兩個 fragment 分別命名為 `<name>.sh` 與 `<name>.ps1`
