## Why

`confluence-team-doc` 只部署在 Claude 端。Codex 端沒有這個 skill，所以 `dev-workflow` 的團隊文件步驟在 Codex 端只能說「本端沒有此能力」。Owner 決定補上 Codex 版。

## What Changes

- 把 `confluence-team-doc` 改為共用 body：`home/.chezmoitemplates/skills/confluence-team-doc.md` 與 `home/.chezmoitemplates/skills/confluence-team-doc/`（`workflow.md`、`doc-taxonomy.md`、`page-anatomy.md`）。
- 兩端各有一組 name-map wrapper，部署到 `~/.claude/skills/confluence-team-doc/` 與 `~/.codex/skills/confluence-team-doc/`。
- Claude 端的渲染結果與改動前逐字相同，只有 frontmatter 的 description 加上引號。
- memory 步驟兩端共用同一條慣例：專案 memory 位於 `<memoryDir>/<repo-slug>/`，Claude 端為 `~/.agent/memory`，Codex 端為 `~/.codex/memories`（與 `handoff`、`pickup` 相同）。只有 `MEMORY.md` 索引與索引 hook 是 Claude 端獨有的，Codex 端的步驟 8 不寫索引行。
- `.chezmoiignore.tmpl` 同時排除兩端的 `.local/`，保留機器本地座標的守衛。
- `dev-workflow` Codex 端的 `teamDoc` 與 `teamDocGap` 改為具備 skill 的敘述，並用 Codex 的 `$` 寫法提及 skill。
- `context/principles.md` 與 `workflow-instructions` 的「工具端無 skill」場景範例改為不指名 Codex 的寫法，使範例在現況下仍成立。
- `docs/codex-cli.md` 補兩句：`.local/space.md` 要在每台機器上建立；`twg` 的 basic-v1 環境變數在 Codex 端未驗證。

## Capabilities

### Modified Capabilities

- `workflow-instructions`：「團隊文件步驟的顯性退化」場景的範例改為「未部署該 skill 的工具端」。規則本身不變。

## Impact

- 不改 `dev-workflow` 的流程行為；只改 Codex 端的能力陳述句。
- Codex 端的 `twg` CLI 能否在 Codex sandbox 內執行，以及它能否看到 `TWG_COMMAND_SURFACE_RESTRICTION=basic-v1`，本次未驗證。此 skill 用到的 Confluence 指令在 help index 中皆為 `basic` 層級，所以 skill 本身不依賴該變數。
