## Why

`tool-dependencies` 有 41 條要求、641 行。其中 13 條只是「某工具由 `.chezmoiexternal.toml` 安裝」，10 條只是「某工具不再經由 Scoop」。每條重述同一規則，並把網址與版本抄了一份，這些值以 `.chezmoiexternal.toml` 為準。3 條標題與內文還用未定義的 `Wave N`。

## What Changes

- 13 條 Windows external 要求併成 1 條，工具特殊約束放在表內。
- 10 條「不再經由 Scoop」要求併成 1 條，install 腳本以萬用名稱 `run_once_install-*.ps1.tmpl` 指稱。
- 3 條 `Wave N` 標題改為指名實際腳本的名稱。

## Capabilities

### Modified Capabilities

- `tool-dependencies`：整併重複要求，移除 `Wave N` 標籤。不改任何行為。

## Impact

- 只改一份 spec。不改任何腳本或 `.chezmoiexternal.toml`。
- 不處理：其餘 `Wave N` 出現在 README、docs、其他 spec，另案處理。
