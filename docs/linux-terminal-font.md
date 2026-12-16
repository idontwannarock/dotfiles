# Linux desktop 終端機字型（Ptyxis）

只適用**原生 Linux desktop**（`.chezmoi.os` 為 `linux`、`.isWSL` 為 `false`，且 PATH 上有 `ptyxis`）。WSL、Windows、macOS，
以及沒有 Ptyxis 的 Linux server 與容器，不下載字型也不跑腳本：它們的字型分別由 Windows Terminal、`run_once_register-fonts`、brew cask 負責。

驗證環境：Ubuntu 26.04、Ptyxis 50.1、GNOME Wayland，經 RDP 連入，2026-12-16。

## 做了什麼

| 步驟 | 由誰負責 |
|------|----------|
| 下載並解壓 `cascadiacode-nf-mono`、`jetbrains-mono` 到 `~/.local/share/fonts/` | `.chezmoiexternal.toml`（與 Windows 共用同一組 pin，Renovate 一次更新兩邊） |
| `fc-cache -f` 重建字型快取 | `run_onchange_after_configure-ptyxis-font.sh.tmpl` |
| 把 Ptyxis 的 `use-system-font` 設為 `false`、`font-name` 設為 `CaskaydiaCove Nerd Font Mono 13` | 同上 |

字號 13 與 Windows Terminal 相同，兩邊都是 1920x1080、96 DPI 時單格大小一致。

## 為什麼兩個 key 都要設

`use-system-font` 預設是 `true`，為 `true` 時 `font-name` 被忽略。只設 `font-name` 在新機器上不會生效。

## 重啟 Ptyxis

Ptyxis 是常駐服務（`ptyxis --gapplication-service`），關掉視窗不會結束程序。**在字型安裝之前啟動的
Ptyxis 不會載入新字型**，症狀是字距異常寬、Powerline 圖示（`U+E0A0`）顯示成帶 `E0 A0` 的方框。
修法是結束程序後重開：

```bash
pkill -x ptyxis    # 會關掉所有終端機視窗；不要從 Ptyxis 裡面執行
```

從 ssh 或另一個終端機執行，再從 Dock 重新開啟。腳本**不會**自己執行這行，因為 apply 可能就在
Ptyxis 裡面跑。

## 失敗時的行為

腳本任何一步失敗都只印 `!!` 警告並以 0 結束，不會中斷 apply。

| 情況 | 行為 |
|------|------|
| `gsettings` 不存在，或沒有 `org.gnome.Ptyxis` schema | 略過，不警告。PATH 上沒有 `ptyxis` 的機器（server、容器）在渲染階段就被擋掉，腳本根本不會跑；到這裡的是有 `ptyxis` 卻沒有 schema 的少見情況 |
| fontconfig 找不到 `CaskaydiaCove Nerd Font Mono` | 警告並印出手動指令，不設定 Ptyxis（避免選到不存在的字型） |
| 沒有使用者 session bus（例如純 ssh、無桌面登入） | 警告並印出兩行手動指令，**不呼叫** `gsettings set` |
| `gsettings set` 失敗，或寫入後讀回不符 | 警告並印出手動指令 |

沒有 session bus 時 `gsettings` 會退回記憶體 backend：`set` 回報成功但什麼都沒存。所以腳本在寫入後
用新的 process 讀回比對。

被略過的情況不會因為再跑一次 `chezmoi apply` 而重試（`run_onchange_` 只在腳本內容改變時重跑）。依警告中的
手動指令，在桌面終端機執行即可。之後才安裝 Ptyxis 的機器例外：腳本渲染由空變非空，下一次 apply 會自動補跑。

## 手動指令

```bash
gsettings set org.gnome.Ptyxis use-system-font false
gsettings set org.gnome.Ptyxis font-name 'CaskaydiaCove Nerd Font Mono 13'
# 還原成系統字型
gsettings reset org.gnome.Ptyxis font-name
gsettings reset org.gnome.Ptyxis use-system-font
```

## 測試

`tests/ptyxis-font.test.sh` 以 stub 的 `fc-cache`、`fc-list`、`gsettings`、`pgrep`、`pkill` 驅動渲染後的
腳本，涵蓋上表每種失敗路徑，並斷言腳本第一行的條件（防止誤放寬到 WSL）。在 Linux 且有 chezmoi 的機器上，另以真的 chezmoi engine 渲染腳本與 `.chezmoiexternal.toml`：原生 Linux 且 PATH 上有 `ptyxis` 才有輸出，`isWSL` 為 `true` 或沒有 `ptyxis` 時為空。CI 的 Render templates 不涵蓋這一段，因為 GitHub runner 沒有 `ptyxis`。
