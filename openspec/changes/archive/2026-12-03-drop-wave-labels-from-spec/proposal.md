## Why

`windows-toolchain-provisioning` 用 `Wave 5`、`Wave 7`、`Wave 10` 指涉歷史事物。這些編號沒有在 spec 內定義，且 `context/principles.md` 規定序號不得承重。

## What Changes

- 兩條要求改成指名實際的 change 或腳本。
- `context/glossary.md` 新增「Wave N」詞條，記下編號對應的 archive change。

## Capabilities

### Modified Capabilities

- `windows-toolchain-provisioning`：移除 `Wave N` 指涉。不改行為。

## Impact

- 一份 spec。腳本與 `.chezmoiexternal.toml` 內的 `Wave N` 註解不動：改腳本註解會讓 `run_once_` 腳本在每台機器重跑，而編號已由詞條定義。
