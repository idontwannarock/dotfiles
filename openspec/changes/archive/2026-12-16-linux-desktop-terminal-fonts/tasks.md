## 1. 字型 external 搬到共用區塊

- [x] 1.1 在 `home/.chezmoiexternal.toml` 把兩個字型 entry 與 `$cascadiaNfVersion`、`$jetbrainsMonoVersion`（含 `# renovate:` 註記）搬進條件 `windows 或 (linux 且非 WSL)` 的新區塊；Windows 區塊其餘內容不動。驗證：在 Windows 用主 checkout 與 worktree 各 `chezmoi execute-template < home/.chezmoiexternal.toml`（`--source` 指明），diff 為空。
- [x] 1.2 在 WSL 確認 `chezmoi data` 的 `isWSL` 為 `true`，同樣渲染 diff 為空，且輸出不含 `cascadiacode`。

## 2. Ptyxis 字型腳本

- [x] 2.1 新增 `home/run_onchange_after_configure-ptyxis-font.sh.tmpl`：body 以 `linux 且非 WSL` 包住；`fc-cache`；schema 守門；D-Bus 守門；設定兩個 key；讀回；全部 `log_warn` + `exit 0`；不結束 Ptyxis。使用 `chezmoi-author` skill 的慣例（log banner、段落說明）。
- [x] 2.2 渲染驗證：Windows 與 WSL 上該腳本渲染為空字串；`chezmoi apply --dry-run --verbose --source <worktree>` 在這兩處不列出新 external、不列出新腳本。

## 3. 實機驗證（fa00085）

- [x] 3.1 在 fa00085 以 tar 複製 worktree 到暫存目錄（未推 branch）；用實機的 chezmoi 渲染腳本，並以 `GSETTINGS_BACKEND=keyfile` 隔離設定寫入，模擬全新機器，不動使用者正在用的 Ptyxis 設定。不跑完整 `chezmoi apply`：worktree 基於的 `origin/main` 比該機 deploy clone 新一個 commit，完整 apply 會連帶套用不相關的差異。
- [x] 3.2 隔離環境讀回 `use-system-font` 為 `false`、`font-name` 為 `'CaskaydiaCove Nerd Font Mono 13'`；真實設定上重跑為 no-op（前後值相同）；`chezmoi managed` 列出 44 個字型 target，手動安裝的 Regular/Bold 與 pinned 3.5.1 zip 的 sha256 相同；暫存檔已刪除。
- [x] 3.3 無 D-Bus 的情境：以 `env -u DBUS_SESSION_BUS_ADDRESS -u XDG_RUNTIME_DIR` 配合不存在的 bus 路徑模擬，確認腳本印 `log_warn`、不寫 gsettings、以 0 結束。

## 4. 文件與測試

- [x] 4.1 更新 README 與 `docs/` 中「Linux 由 host terminal 管字型」的敘述；新增 Linux desktop 字型說明（含重啟 Ptyxis 的注意事項）。
- [x] 4.2 執行 repo 既有的 shell 測試與 Pester 測試，結果貼證據；`openspec validate linux-desktop-terminal-fonts` 通過。
