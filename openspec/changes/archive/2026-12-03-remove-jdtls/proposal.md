## Why

jdtls（Eclipse JDT Language Server）已無人使用。Claude 的 `jdtls-lsp` plugin 已退役，唯一剩下的呼叫者是 `~/.local/bin/jdtls` wrapper 本身。整條安裝鏈（Linux 的 install-03 下載、Windows 的 external、wrapper、mirror workflow）因此沒有存在理由。

## What Changes

- 刪除 jdtls 的安裝來源：Linux install-03 的下載區塊、Windows `.chezmoiexternal.toml` 的 `.local/opt/jdtls` external、`dot_local/bin/jdtls` 與 `jdtls.cmd` wrapper。
- 刪除 mirror 鏈：`.github/scripts/mirror-jdtls.sh` 與 `mirror-externals.yml` 的 jdtls matrix 項。vim 與 dos2unix 不受影響。
- 以 `home/.chezmoiremove` 列名清除已部署的 jdtls 路徑（兩個 OS 都列，不存在者為 no-op）。
- `home/.chezmoiignore.tmpl` 移除 `.local/bin/jdtls.cmd` 條目（來源已不存在）。
- 保留 `jdtls-lsp@claude-plugins-official` 在退役清單的列（退役清理，需繼續卸載既有機器上的 plugin 與 cache）。
- 保留 Scoop 清理腳本中對 jdtls 的條目（歷史遷移清理，仍要清理尚未清掉 scoop 副本的機器）。
- 修正 spec 與文件中仍把 jdtls 當現行的句子。

## Capabilities

### New Capabilities

無。

### Modified Capabilities

- `tool-dependencies`：移除六個只描述 jdtls 的要求。Scoop 清理腳本的要求保留。
- `claude-config`：退役清單的 jdtls-lsp 列保留；移除「不中斷後續 jdtls 步驟」的敘述。
- `external-version-automation`：mirror 工具從 vim、jdtls、dos2unix 改為 vim、dos2unix。
- `external-tool-mirroring`：mirror 工具從三個改為兩個（vim、dos2unix）。

## Impact

- 之後 `chezmoi apply` 會刪除各機器上殘留的 `~/.local/bin/jdtls`、`~/.local/bin/jdtls.cmd`、`~/.local/opt/jdtls`、`~/.local/share/jdtls`。
- 不改 Claude plugin 的退役流程，不改 Scoop 清理腳本。
- 既有的 GitHub Releases `mirror-jdtls-*` 不刪除，仍可下載。它們不再被 repo 引用。
