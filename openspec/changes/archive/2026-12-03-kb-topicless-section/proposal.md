## Why

`doc-taxonomy.md` 允許沒有主題的通用 KB，標題寫成 `[KB] Subject`。但 spec 規定登記時放在對應 `[Topic]` 的 `<h2>` 下，無主題頁沒有可放的位置。

## What Changes

- KB 索引頁新增 `其他` `<h2>`，收無主題的 `[KB] Subject`。
- `confluence-kb-indexing`：命名要求允許省略 `[Topic]`，登記要求新增 `其他` 的分支與一個 scenario。
- `doc-taxonomy.md`、`page-anatomy.md` §9、`workflow.md` §7b 同步。

## Capabilities

### Modified Capabilities

- `confluence-kb-indexing`：無主題 KB 的登記位置。

## Impact

- 不改 Confluence 上任何現有頁面。第一次登記無主題 KB 時才建立 `其他` 小標題。
- `其他` 與既有的「未分類 / 待整理」不同：前者的頁面已符合命名文法，後者是遷移積壓。
