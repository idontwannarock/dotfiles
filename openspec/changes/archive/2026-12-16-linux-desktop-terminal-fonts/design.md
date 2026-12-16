## Context

- `.chezmoiexternal.toml` 第 64–376 行整段在 `{{- if eq .chezmoi.os "windows" }}` 內，兩個 Nerd Font
  entry 與其版本變數 `$cascadiaNfVersion`、`$jetbrainsMonoVersion` 都在這個區塊裡。
- Go template 的 `:=` 變數作用域是宣告它的區塊。只搬 entry、不搬變數，Linux 渲染會直接失敗。
- `run_once_install-fonts.sh.tmpl` 在 Linux 只印 `skip`。`run_once_` 以內容雜湊為 key，改它的
  渲染輸出會讓所有 Linux、WSL、macOS 機器重跑一次。
- 實機 `fa00085`：字型 12 個 `.ttf` 已手動放在 `~/.local/share/fonts/cascadiacode-nf-mono/`，與
  external 的目的地同名同內容；Ptyxis 啟動於字型安裝之前。
- 使用者的約束：不得弄壞目前的 WSL 環境。`chezmoi.toml` 的 `sourceDir` 指向主 checkout，驗證時
  必須明確指定 `--source`。

## Goals / Non-Goals

**Goals:**
- 原生 Linux desktop 一次 apply 得到字型與 Ptyxis 設定。
- 對 Windows、WSL、macOS 的渲染結果零變動，且能以 diff 證明。
- 失敗軟著陸，不使 apply 中止。

**Non-Goals:**
- 不設定 Ptyxis 的快捷鍵、配色、`cell-width-scale`。
- 不處理 `gnome-terminal` 或其他終端機。
- 不安裝輸入法（另案）。
- 不新增第二條字型下載路徑，不動 Windows 的 register 腳本。

## Decisions

1. **重用 external，不新增下載。** 把兩個字型 entry 連同 `# renovate:` 註記與版本變數，搬到
   獨立區塊 `{{- if or (eq .chezmoi.os "windows") (and (eq .chezmoi.os "linux") (not .isWSL)) }}`。（已被檔尾 Post-review amendments 取代：多了 `(lookPath "ptyxis")`）
   替代方案：在 shell script 內 `curl` 下載。否決：版本會與 Renovate 管理的 pin 分叉。
2. **新增腳本，不改 `run_once_install-fonts.sh.tmpl`。** 新檔
   `run_onchange_after_configure-ptyxis-font.sh.tmpl`，body 以
   `{{- if and (eq .chezmoi.os "linux") (not .isWSL) -}}` 包住。其他 OS 渲染為空字串，chezmoi 不會
   執行（與 `run_onchange_install-herdr-skill.sh.tmpl` 同機制）。`after_` 保證 external 先 extract。（條件已被檔尾 Post-review amendments 改為多加 `(lookPath "ptyxis")`）
   不用純 `run_`：純 `run_` 會讓 `chezmoi verify` 一直是紅的（已知）。
3. **兩個 gsettings key 一起設。** `use-system-font` 預設 `true`，只設 `font-name` 無效；實機因
   `use-system-font` 已是 `false` 而掩蓋了這點。
4. **用 D-Bus 守門。** 沒有 `DBUS_SESSION_BUS_ADDRESS` 時，gsettings 會退回記憶體 backend，
   `set` 看似成功卻不儲存。有 `/run/user/$UID/bus` 就匯出兩個變數；兩者都沒有就 `log_warn` 結束。
5. **不結束 Ptyxis。** apply 可能正在 Ptyxis 裡跑，`pkill` 會殺掉 apply 自己與使用者的 session
   （實機已發生過一次）。改為警告需重開。
6. **字型字串寫成腳本內的字面值。** 改字型就改腳本內容，`run_onchange_` 因此重跑。
7. **失敗一律 `log_warn` + `exit 0`。** 與既有 `install-herdr-skill`、codex-plugins 腳本一致。

## Risks / Trade-offs

- [`.isWSL` 在 external 模板內不可用] → 它是 `.chezmoi.toml` 的 data，external 以同一份 data 渲染；
  以 `chezmoi execute-template` 在 Windows 與 WSL 上實測。
- [Windows 的 external 渲染被意外改動] → 以主 checkout 與 worktree 各渲染一次 diff，輸出必須為空。
- [腳本被跳過後不會重試（無 D-Bus 的 soft-landing）] → warning 內寫明「在桌面 session 內改跑
  `chezmoi apply`」；`run_onchange_` 依內容雜湊，已執行過的相同內容不會重跑，所以 warning 同時附
  兩條手動 `gsettings set` 指令。
- [既有 Ptyxis 程序不會載入新字型] → 只警告；使用者需結束 `ptyxis` 程序後重開。
- [字型已被手動放在同目錄] → external 會直接接管該目錄；內容相同（同一個 zip），無衝突。
- [目標只有 GNOME 的 Ptyxis] → schema 不存在即略過，其他桌面不受影響。

## Migration Plan

1. 在 worktree 實作，以 `--source` 指向 worktree 驗證渲染 diff（Windows、WSL）。
2. 在 `fa00085` 以暫存目錄渲染腳本，用 `GSETTINGS_BACKEND=keyfile` 隔離寫入（模擬全新機器，不動使用者的真實設定），
   讀回兩個 key；再對真實設定重跑確認為 no-op；最後刪除暫存檔。
3. 回滾：還原 commit 即可；`gsettings reset org.gnome.Ptyxis font-name` 與 `use-system-font`。

## Open Questions

- 無。字號 `13` 已在實機與 Windows Terminal 對齊驗證。

## Post-review amendments (same branch)

Surgical review (correctness + design lenses) changed four things after the first commit:

- **Gate adds `lookPath "ptyxis"`** to both the font externals and the script. Gating on "not WSL" alone
  also matched headless Linux servers and containers, which would download two zips for nothing, and an
  external download failure aborts the whole apply. When Ptyxis is installed later the script's render
  turns from empty to non-empty, so `run_onchange_` runs it then.
- **Ptyxis schema check runs before the font check**, so a machine with nothing to configure no longer
  prints a font warning.
- **The missing-font warning prints the manual commands** instead of "apply again": a plain apply does
  not re-run an unchanged `run_onchange_` script.
- **`run_once_install-fonts.sh.tmpl` gets a native-Linux branch** (`else if and (not .isWSL) (lookPath
  "ptyxis")`) so its skip message stops saying the host terminal owns fonts. The WSL and macOS renders
  are byte-identical to before (checked by diffing renders), so their `run_once_` hash does not change.

Declined: dropping the no-session-bus branch and the already-configured pre-check as "redundant with the
read-back". The first gives a precise message instead of "did not stick" and is a stated requirement; the
second keeps a re-run from rewriting settings the user may have changed since.

Second review round (on the fix commits) added externals-gate assertions to the test and corrected the doc
table. Declined: removing the native-Linux branch in `run_once_install-fonts.sh.tmpl` for a neutral message in
the shared `else`. The neutral message would change the WSL render, and with it the WSL `run_once_` hash;
keeping WSL and macOS byte-identical is the stronger property. Cost accepted: one more copy of the gate, and a
one-time harmless re-run of a log-only script on native Linux.
