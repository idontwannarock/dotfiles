## MODIFIED Requirements

### Requirement: render 的是真實佈局，不得移除任何被引用的檔案
Workflow SHALL 在完整的 checkout 上執行 dry run，SHALL NOT 為了加速或去網路化而刪除、清空或替換 `home/` 下任何檔案。

`--exclude=externals` 只跳過「套用」archive，**不會**阻止 chezmoi 在建 target state 時抓取它們，`--refresh-externals=never` 同樣無效——那些 entry 供應目錄內容。因此本 workflow 每個 OS 會下載約 35 MB、耗時數秒。此成本為刻意接受。

理由來自一次實測失敗：初版刪除 `home/.chezmoiexternal.toml` 以換取 0.2 秒且零網路，Windows 在第一次 CI 就紅——當時的 `run_onchange_before_clear-readonly-externals.ps1.tmpl`（後已於 ff5625c 退役）以 `include` 讀該檔案，並斷言其中有五個 `$jdkNNVersion` pin。刪掉被別的 template 讀取的檔案，render 出來的是一個不存在的樹；那個版本會是又快又綠，但驗的是錯的佈局。

保留檔案同時使「單獨 render externals」的步驟成為多餘：在 `--exclude=externals` 之下它仍是 target state 的一部分，其 `{{ }}` 錯誤仍會讓本 job 失敗。

#### Scenario: externals 檔案自身的 template 壞掉
- **WHEN** `.chezmoiexternal.toml` 的 `{{ }}` 語法錯誤
- **THEN** workflow 失敗，錯誤指出該檔案與行號

#### Scenario: 提議刪檔加速
- **WHEN** 有人為了去除網路依賴而提議在 render 前移除或清空 `.chezmoiexternal.toml`
- **THEN** SHALL 拒絕；URL 健康度由 `validate-externals.yml` 負責，但**佈局完整性**是本檢查的前提
