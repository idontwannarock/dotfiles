## Why

`confluence-kb-indexing` 要求 `SKILL.md` 硬編 KB 索引頁的 page ID，並在 spec 內寫出空間名與該 ID。但 skill 已改成把座標放在 `.local/space.md`，該檔刻意不進版本控制，因為 skill 隨公開的 dotfiles repo 發佈（`home/.chezmoitemplates/skills/confluence-team-doc.md:5`）。依這份 spec 修改 skill 的人，會把座標寫進公開 repo。

## What Changes

- 兩個要求改成：座標由 `.local/space.md` 提供，repo 內現行檔案不得寫出。
- spec 內的空間名與 page ID 移除。

## Capabilities

### New Capabilities

無。

### Modified Capabilities

- `confluence-kb-indexing`：座標的來源與公開性。

## Impact

- 只改一份 spec。
- 不處理：`openspec/changes/archive/` 內既有的座標。archive 刻意保持原樣，且 git 歷史已含這些值。要不要輪替或下架該頁，由你判斷。
