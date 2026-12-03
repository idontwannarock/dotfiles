## MODIFIED Requirements

### Requirement: top-level prompt 以絕對路徑指向共用 reference

各 AI tool 載入的 prompt 與 skill SHALL 以絕對路徑 `~/.agent/reference/...` 指向共用 reference，而非相對於該檔的「alongside this file」。共用指標 SHALL 置於被多 tool 渲染的共用 body（`home/.chezmoitemplates/`），使單一修改對所有 tool 生效。

#### Scenario: 指標一處改、雙 tool 生效

- **WHEN** `chezmoi apply` 渲染 `~/.claude/skills/finish-branch/SKILL.md` 與 `~/.codex/skills/finish-branch/SKILL.md`
- **THEN** 兩者都以 `~/.agent/reference/git-worktree-hazards.md` 的絕對路徑指向 reference
- **AND** 內文中的指標僅在共用 body `home/.chezmoitemplates/skills/finish-branch.md` 維護一份；兩個 wrapper 的 `description` 另含同一路徑

#### Scenario: skill 內的 reference 連結指向新路徑

- **WHEN** `dev-workflow` skill 引用 `~/.agent/reference/` 下的檔案
- **THEN** 連結指向 `home/dot_agent/reference/` 中存在的檔案
- **AND** 無任何連結指向已移除的 `~/.claude/bare-worktree-workflow.md` 或 `~/.agent/reference/bare-worktree/`
