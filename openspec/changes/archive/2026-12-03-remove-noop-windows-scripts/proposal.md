## Why

`run_once_install-containers.ps1.tmpl`、`run_once_install-fonts.ps1.tmpl`、`run_once_install-01-runtimes.ps1.tmpl` 在 Windows 上只剩 `Log-Skip`。每支的標頭是「工具搬去哪了」的歷史指標。每次 apply 它們各印一行「無事可做」，標頭裡的事實也已在 `.chezmoiexternal.toml`、README 與 spec 中。

## What Changes

- 刪除這 3 個檔案。對應的 `.sh.tmpl`（Unix）不動。
- `windows-toolchain-provisioning` 的一條要求與 `tool-dependencies` 的兩處文字，改以 `run_once_install-*.ps1.tmpl` 指稱，不再指名已刪的檔案。
- README、`chezmoi-author` Windows 參考、`run_install-02-npm-tools.ps1.tmpl` 的註解同步。

## Capabilities

### Modified Capabilities

- `windows-toolchain-provisioning`、`tool-dependencies`：改以萬用名稱指稱 install 腳本。要求的內容不變。

## Impact

- 已 apply 過的機器：chezmoi 的 script state 留著舊紀錄，無害。不需 `.chezmoiremove`，因為這些腳本沒有 target 檔。
- `run_install-02-npm-tools` 的排序不受影響：`install-01-nvm` 本來就排在 `install-01-runtimes` 前面。
