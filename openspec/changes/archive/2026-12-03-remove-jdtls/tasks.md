## 1. 安裝來源與 wrapper

- [x] 1.1 刪除 `home/dot_local/bin/jdtls`、`jdtls.cmd`（`git rm`）
- [x] 1.2 `run_onchange_install-03-claude-config.sh.tmpl` 移除 jdtls 下載區塊；退役清單的 jdtls-lsp 列保留
- [x] 1.3 `run_onchange_install-03-claude-config.ps1.tmpl` 移除 jdtls 的 scoop 註解；退役清單的 jdtls-lsp 列保留
- [x] 1.4 `home/.chezmoiexternal.toml` 移除 `.local/opt/jdtls` external 與 `$jdtlsVersion`；檔首註解拿掉 jdtls
- [x] 1.5 `home/.chezmoiignore.tmpl` 移除 `.local/bin/jdtls.cmd` 條目與其註解

## 2. 已部署殘留

- [x] 2.1 `home/.chezmoiremove` 列出 `.local/bin/jdtls`、`.local/bin/jdtls.cmd`、`.local/opt/jdtls`、`.local/share/jdtls`，附理由

## 3. Mirror 鏈

- [x] 3.1 刪除 `.github/scripts/mirror-jdtls.sh`（`git rm`）
- [x] 3.2 `.github/workflows/mirror-externals.yml` 的 matrix 改為 `[vim, dos2unix]`，註解改為兩個
- [x] 3.3 `docs/renovate.md` 的 mirror 表與文字拿掉 jdtls

## 4. 文件

- [x] 4.1 `README.md` 拿掉 Wave 11 jdtls 註記
- [x] 4.2 `docs/claude-code.md` 拿掉 jdtls 與 JDK 21+ 依賴列（JDK 只為 jdtls 而列）
- [x] 4.3 `context/glossary.md` 的 external-tool mirroring 條目拿掉 jdtls

## 5. Spec（本 change 的 delta）

- [x] 5.1 `tool-dependencies`：REMOVED 六個 jdtls 專屬要求
- [x] 5.2 `claude-config`：MODIFIED，移除「後續 jdtls 步驟」敘述
- [x] 5.3 `external-version-automation`：MODIFIED，mirror 工具改為 vim、dos2unix
- [x] 5.4 `external-tool-mirroring`：MODIFIED，mirror 工具改為兩個；移除 jdtls 場景
- [x] 5.5 `external-version-automation` 的 Purpose 段落拿掉 jdtls（Purpose 不在 delta 範圍內，直接改）

## 6. 驗證

- [x] 6.1 `openspec validate remove-jdtls`
- [x] 6.2 `openspec archive remove-jdtls -y` 後 `openspec validate --all`
- [x] 6.3 `tests/*.test.sh` 中與觸及檔案相關者執行通過
- [x] 6.4 `chezmoi execute-template` 渲染 `.chezmoiignore.tmpl` 與各 install-03 腳本
- [x] 6.5 `grep -rni jdtls` 只剩刻意保留的項目
- [x] 6.6 `chezmoi apply --dry-run` 列出 jdtls 路徑的移除（若 worktree 來源可用）
