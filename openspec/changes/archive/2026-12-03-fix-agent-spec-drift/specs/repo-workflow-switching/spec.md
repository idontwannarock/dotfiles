## MODIFIED Requirements

### Requirement: A user-level skill covers switching a repo's development workflow

The dotfiles source SHALL provide a Claude-only, user-level skill at
`home/dot_claude/skills/switch-repo-workflow/SKILL.md` that documents the procedure for
changing which development-workflow skills are active in a given repository. The skill
SHALL be a plain `SKILL.md`, not a `.chezmoitemplates/skills/*.md` body plus wrapper, and
SHALL have no Codex counterpart under `home/dot_codex/skills/`.

#### Scenario: Skill deploys to the user skills directory

- **WHEN** `chezmoi apply` runs on any machine
- **THEN** `~/.claude/skills/switch-repo-workflow/SKILL.md` exists
- **AND** no directory `~/.codex/skills/switch-repo-workflow` is created

#### Scenario: Skill is model-invocable by topic

- **WHEN** a new Claude Code session lists its available skills
- **THEN** `switch-repo-workflow` appears in that listing with a `description` naming both
  Chinese and English trigger phrasing for switching a repo's workflow (Chinese as quoted trigger phrases, English in the `Use when` clause)
