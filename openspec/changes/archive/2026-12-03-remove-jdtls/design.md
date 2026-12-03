## Context

jdtls 有三條獨立的安裝路徑，外加一條 mirror 鏈與一份 wrapper：

- Linux：`run_onchange_install-03-claude-config.sh.tmpl` 下載 Eclipse snapshot 至 `~/.local/share/jdtls`。
- Windows：`.chezmoiexternal.toml` 整包解壓至 `~/.local/opt/jdtls`，`dot_local/bin/jdtls` 與 `jdtls.cmd` 啟動它。
- Mirror：`mirror-externals.yml` 的 jdtls matrix 項與 `mirror-jdtls.sh`，把 Eclipse tarball 重新託管到本 repo 的 Releases。
- Scoop 殘留：`run_once_after_migrate-scoop-cleanup.ps1.tmpl` 卸載舊的 scoop 副本，並清除 `~/scoop/shims/jdtls*`。

## Decisions

- **整串移除，不留 stub。** wrapper 與 external 同時刪除，不留「已停用」的空殼。
- **部署殘留用 `.chezmoiremove` 清。** 刪除來源只會讓 chezmoi 停止管理，已部署的檔案仍留在各機器上。
- **退役清單的 jdtls-lsp 列保留。** 既有機器仍安裝著這個 plugin；刪掉列會讓它留在 `enabledPlugins`，並被 `run_update-claude-plugins` 持續更新。
- **Scoop 清理腳本保留。** 它是一次性遷移（`run_once_`），會在尚未清掉 scoop 副本的機器上執行一次。刪掉它，那些機器上的 `~/scoop/shims/jdtls.cmd` 會與 `~/.local/bin/jdtls.cmd` 競爭。
- **`docs/claude-code.md` 的退役 plugin 表保留 jdtls-lsp 列**，理由同上。
- **`context/glossary.md` 與 `docs/renovate.md` 只改事實句。** 「三個 mirror 工具」改為「兩個」，列名拿掉 jdtls。
- **`.chezmoiexternal.toml` 檔首註解的工具清單拿掉 jdtls。** 此清單是 Renovate 延後工具的提示，不是要求。
- **Purpose 段落的 jdtls 字樣直接改。** OpenSpec delta 只能改 Requirement，不能改 Purpose。Purpose 是描述文字，不影響 archive 合併。

## Risks

- 機器上的 `~/.local/bin/jdtls` 會在 apply 時刪除。若有人在 PATH 上手動依賴它，會失效。owner 已確認無人使用。
- `chezmoi apply` 只在各機器執行後才生效。合併後，未 apply 的機器仍保有 jdtls 檔案，直到下次 apply。
- `mirror-jdtls-*` 的 GitHub Releases 仍存在，本 change 不刪除。
