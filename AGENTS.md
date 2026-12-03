# Codex 專案指引

## 專案性質

跨平台個人設定檔管理專案，透過 [chezmoi](https://www.chezmoi.io/) 同步到 Windows、macOS、Linux/WSL。
這個 repo 是 dotfiles 的 source of truth，不是目前電腦上已生效的最終設定檔集合。

## 變更流程

1. 先在目前電腦的實際環境測試設定是否可用。
2. 確認生效後，再把對應變更同步回這個 repo。
3. 優先維持跨平台一致性，至少考慮 Windows、macOS、Linux/WSL。
4. 行為有改變時，更新 README 或 `docs/` 下的對應文件。

## 本 repo 的相關位置

chezmoi 的 source state 全部位於 `home/`（由 root 的 `.chezmoiroot` 指向）；root 只放
不部署的專案基礎建設（CI 原始碼、文件、測試、OpenSpec）。

- `home/dot_claude/`：由 chezmoi 管理並部署到 `~/.claude/`
- `home/dot_codex/`：由 chezmoi 管理並部署到 `~/.codex/`
- `docs/claude-code.md`：Claude Code 設定與 workflow 說明
- `.claude/CLAUDE.md`：Claude Code 的入口（root，不部署）。它以 `@../AGENTS.md` 匯入本檔，兩個工具共用同一份規則

## Codex 對齊原則

當任務與 Claude/Codex 體驗對齊有關時：

- 優先沿用這個 repo 既有 workflow，而不是發明第二套平行規則。
- Codex 原生能力優先：`AGENTS.md`、skills、profiles、MCP、subagents。
- 不要依賴 `model_instructions_file` 覆蓋內建 prompt；那只適合非常特殊的情況。
- 如果需要對齊 Claude 的 `/git:*`、`/code:*`、OpenSpec 或 worklog 流程，優先參考 `home/dot_claude/CLAUDE.md` 與 `docs/claude-code.md`，再用 Codex 的 skills/subagents 重新表達。
