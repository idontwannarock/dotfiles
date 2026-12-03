## Why

八份 spec 與程式碼不一致。程式碼是對的，spec 寫錯了。這個 change 只修 spec 的文字，不改程式行為。

## What Changes

- `external-version-automation`：Renovate 與 validate-externals 也涵蓋 opt-archives 腳本。刪除 JDK 的過時 scenario。
- `windows-toolchain-provisioning`：Go 由 opt-archives 腳本安裝，不再由 `.chezmoiexternal.toml` 提供。
- `pwsh-msi-provisioning`：MSIX 警告改用 `Log-Warn`。報錯要求只涵蓋下載、簽章與安裝。移除 MSIX 屬 best-effort。
- `external-tool-mirroring`：workflow 是一個 matrix job。說明沒有 `MIRROR_PAT` 時的行為。
- `chezmoi-structure`：Windows 會部署 `.bashrc` 與 `.shell_common`。只有 `.zshrc` 被排除。
- `tools-build-check`：workflow 沒有 `paths` filter。statusline 沒有平台分流檔。
- `pester-test-ci`：安裝 Pester 6。paths 包含 profile 片段目錄。
- `chezmoi-script-conventions`：段落目的只在 verbose 模式印出。結束 banner 含秒數。fragment 副檔名規則只適用於有兩個版本的 fragment。
- 同步修正 `chezmoi-author` skill 的 log 表格，以及 `test-tools-build.yml` 的一段註解。

## Capabilities

### Modified Capabilities

- `external-version-automation`：修正 Renovate 檔案範圍與 CI gate 範圍，刪除過時 scenario。
- `windows-toolchain-provisioning`：Go 的安裝來源改為 opt-archives 腳本。
- `pwsh-msi-provisioning`：警告函式與失敗報錯範圍。
- `external-tool-mirroring`：matrix job 與 PAT 的 fallback。
- `chezmoi-structure`：`.chezmoiignore.tmpl` 的 OS 排除規則。
- `tools-build-check`：觸發方式與 statusline 編譯要求。
- `pester-test-ci`：Pester 版本與 paths filter。
- `chezmoi-script-conventions`：verbose 段落目的、END banner 格式、fragment 副檔名規則。

## Impact

- 修改 8 份 spec 的要求與 scenario，以 delta 形式寫在本 change 內。
- 修改 `home/.chezmoitemplates/skills/chezmoi-author.md` 的一行表格，與 `.github/workflows/test-tools-build.yml` 的一段註解。
- 不改任何腳本行為，也不改 `.chezmoiexternal.toml`。
- 不處理：OpenSpec delta 不涵蓋 Purpose 段落。`tools-build-check` 與 `pester-test-ci` 的 Purpose 仍含舊說法，另案處理。
