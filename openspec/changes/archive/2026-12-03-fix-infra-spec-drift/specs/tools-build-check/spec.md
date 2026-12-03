## MODIFIED Requirements

### Requirement: tools/ 下的可編譯原始碼 SHALL 在 PR 階段被建置驗證

`tools/` 之下由 CI 編譯發佈的原始碼（`tools/statusline/` 的 Go、`tools/passgen/` 的 Rust）SHALL 由一支 GitHub Actions workflow 在 pull request 階段建置驗證。建置或測試失敗 SHALL 使 workflow 失敗。

此 workflow SHALL 在每個針對 `main` 的 pull request 時觸發，且 MUST NOT 使用 `paths` filter。是否編譯由 workflow 內的 `changes` job 判斷：PR 觸及 `tools/` 或 workflow 檔本身時編譯；否則編譯 job 跳過，必要的 `tools-gate` 直接通過。與 `pester-test-ci` 同理，此為純檢查型 workflow，MUST NOT 掛在 `push` to `main` 上——`release-*` workflow 已在 merge 後編譯。

此 workflow MUST NOT 產出 artifact 或發佈 release；那是 `statusline-release` 與 `release-passgen` 的職責。

#### Scenario: 觸及 tools/ 的 PR 觸發建置檢查

- **WHEN** 開啟針對 `main` 的 pull request，其中含 `tools/` 下的變更
- **THEN** 建置檢查 workflow 觸發

#### Scenario: 未觸及 tools/ 的 PR 跳過編譯並通過

- **WHEN** pull request 只含 `home/`、`docs/`、`tests/` 或 `openspec/` 的變更
- **THEN** 建置檢查 workflow 仍執行；`changes` 判定為不相關，`go` 與 `rust` job 跳過，`tools-gate` 回報成功

#### Scenario: 編譯失敗使 workflow 失敗

- **WHEN** `tools/statusline/` 或 `tools/passgen/` 存在編譯錯誤
- **THEN** 對應 job 以非零 exit code 結束，PR 顯示失敗

#### Scenario: 不產出發佈物

- **WHEN** 建置檢查 workflow 執行完成
- **THEN** 未上傳任何 artifact、未建立或更新任何 GitHub Release

### Requirement: Go 端 SHALL 涵蓋 release 產出的全部平台組合

statusline 的建置驗證 SHALL 對 `statusline-release` 所產出的每一個 `GOOS`/`GOARCH` 組合各建置一次，而非僅建置 runner 的原生平台。

此要求的理由：Go 會依檔名後綴（如 `_windows.go`）與 build tag，只在特定 `GOOS` 下編譯檔案。單一平台的建置看不到其他平台的檔案，會讓那些檔案的編譯錯誤一路漏到 merge 後的 release 階段才爆發。目前 `tools/statusline/` 只有 `statusline.go` 與其測試，尚無平台分流檔。

#### Scenario: 四個平台組合皆被建置

- **WHEN** 建置檢查 workflow 執行 Go job
- **THEN** linux/amd64、darwin/amd64、darwin/arm64、windows/amd64 四組各完成一次建置

#### Scenario: 僅 Windows 可見的檔案有錯誤時被攔截

- **WHEN** 一個只在 windows 編譯的檔案（例如 `foo_windows.go`）存在編譯錯誤，而其他檔案正常
- **THEN** windows/amd64 的建置失敗，workflow 變紅（不因 linux 建置成功而放行）
