## 1. Test seam（先寫測試，確認紅燈）

- [x] 1.1 新增 `tests/createnewlog.test.sh`：用 PATH 上的假 `gh` 與假 `sleep`，載入 `home/.chezmoitemplates/shell-common/base` 的 `createnewlog`，驗證三個情境：run 失敗（`gh run view` 回 `completed`/`failure`）退出非零且訊息含 run URL；`gh run watch` 先 502 再成功時退出 0；`gh run watch` 非零但 `gh run view` 回 `completed`/`success` 時退出 0。
- [x] 1.2 執行 `bash tests/createnewlog.test.sh`，確認「502 後重試」與「watch 非零但 run 已成功」兩個情境為紅燈。

## 2. POSIX 版

- [x] 2.1 修改 `home/.chezmoitemplates/shell-common/base` 的 `createnewlog`：`gh run watch` 非零時依 design D1 判斷，最多 120 次、間隔 5 秒；失敗訊息附 run URL。
- [x] 2.2 執行 `bash tests/createnewlog.test.sh`，確認全部通過。

## 3. PowerShell 版

- [x] 3.1 修改 `home/Documents/exact__shared-profile.d/10-aliases.ps1` 的 `createnewlog`，判斷順序與訊息與 POSIX 版一致，錯誤處理沿用 `[Console]::Error.WriteLine` + `$global:LASTEXITCODE`。
- [x] 3.2 以假 `gh`（PATH 上的 `gh.cmd` 或函式）在 `pwsh` 中驗證與 1.1 相同的三個情境。

## 4. 文件與驗證

- [x] 4.1 檢查 `docs/powershell.md` 與 `docs/bash.md` 對 `createnewlog` 的描述；行為有改變處同步更新。
- [x] 4.2 執行 `openspec validate createnewlog-watch-retry`，確認通過。
