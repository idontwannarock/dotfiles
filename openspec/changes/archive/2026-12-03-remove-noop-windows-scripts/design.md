## Decisions

- 刪除而不是保留：保留的唯一功能是標頭裡的指標地圖，而地圖內容已在 README 的「Windows 來源」欄與 `.chezmoiexternal.toml` 中。
- `install-01-` 前綴原本是 `02-npm-tools` 的排序錨點。Windows 上錨點已由 `install-01-nvm` 擔任（#380）。
- `run_once_after_migrate-scoop-wave10-toolchain.ps1.tmpl` 與 `run_once_register-fonts.ps1.tmpl` 的註解仍提到已刪檔案。不改：改註解會讓這兩支 `run_once_` 腳本在每台機器重跑。
