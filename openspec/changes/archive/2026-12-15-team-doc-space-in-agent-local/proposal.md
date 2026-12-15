## Why

`confluence-team-doc` 讀 skill 旁邊的 `.local/space.md`。Claude 與 Codex 各部署一份 skill，所以每台機器要手動建兩份座標檔。

## What Changes

- 座標檔改放 `~/.agent/local/confluence-team-doc/space.md`，Claude 與 Codex 的 skill 讀同一份。
- skill 在新路徑缺檔時，再找舊的 `.local/space.md` 並提示搬移。
- 私有 workspace `dotfiles-shoalter` 用 `create_` 檔在缺檔時建立一次，之後不覆蓋，因為 skill 會把修正過的 page ID 寫回這個檔。
- 刪掉 `home/.chezmoiignore.tmpl` 裡為 skill 旁 `.local` 設的排除。
- `confluence-kb-indexing` 的兩處路徑改為新位置。

## Capabilities

### Modified Capabilities

- `confluence-kb-indexing`：座標檔的位置。

## Impact

- 座標仍不進 public repo。
- 已有舊 `.local/space.md` 的機器：skill 仍能找到，提示搬移。
- 裝了 `dotfiles-shoalter` 的機器，下一次 `chezmoi apply` 會建立新檔；已存在則不動。
