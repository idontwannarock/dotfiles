## Why

原生 Ubuntu desktop（非 WSL）的 Ptyxis 沒有字型設定：`.chezmoiexternal.toml` 只在 Windows 抓
Nerd Font，`run_once_install-fonts.sh.tmpl` 在 Linux 只印 `skip`。實機 `fa00085` 上字型是手動
裝的，而且 Ptyxis 在字型安裝前啟動，沒載入新字型，畫面出現字距過寬與 `U+E0A0` 方框。
這台是第一台原生 Linux desktop，新機器或重灌必須能重現同樣的結果。

## What Changes

- 兩個 Nerd Font external（`cascadiacode-nf-mono`、`jetbrains-mono`）改為 Windows 與「原生 Linux
  （非 WSL）」都啟用。版本號與 `# renovate:` 註記隨 entry 一起搬到新區塊，不新增第二條下載路徑。
- 新增 `run_onchange_after_` 腳本，只在原生 Linux 渲染：重建 fontconfig 快取，並在偵測到 Ptyxis
  時把 `use-system-font` 設為 `false`、`font-name` 設為 `CaskaydiaCove Nerd Font Mono 13`。
- 該腳本在 WSL、Windows、macOS 渲染為空字串，chezmoi 不會執行它。
- 任何一步失敗只印 `log_warn` 並 `exit 0`，不得使 apply 失敗。腳本不得結束 Ptyxis 程序。
- 更新 `docs/` 與 README 中「Linux 由 host terminal 管字型」的敘述。

## Capabilities

### New Capabilities

- `linux-desktop-terminal-font`：原生 Linux desktop 的字型安裝與 Ptyxis 字型設定，含失敗軟著陸與
  對其他 OS 零影響的界線。

### Modified Capabilities

- `tool-dependencies`：「兩個 Nerd Font 由 chezmoi-external archive 提供」的適用範圍從 Windows
  擴大到 Windows 與原生 Linux。

## Impact

- `home/.chezmoiexternal.toml`：字型 entry 搬到新的條件區塊。
- 新檔 `home/run_onchange_after_configure-ptyxis-font.sh.tmpl`。
- 文件：`docs/`、README。
- 其他 OS 的渲染結果（external 與 script）不變，以渲染輸出 diff 驗證。
- 不新增外部相依，字型來源沿用已 pin 的 release。
