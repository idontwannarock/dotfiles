## MODIFIED Requirements

### Requirement: .chezmoiignore.tmpl 排除非 dotfile 項目
chezmoi source root（`home/`）SHALL 包含 `.chezmoiignore.tmpl`，依 OS 排除不適用的檔案。（repo 基礎建設位於 source root 之外，毋須由此排除。）

#### Scenario: Windows 專屬目錄在非 Windows 環境排除
- **WHEN** chezmoi apply 在 macOS 或 Linux 執行
- **THEN** `Documents/` 目錄不被部署

#### Scenario: zsh 設定只部署到 macOS
- **WHEN** chezmoi apply 在 Windows 或 Linux 執行
- **THEN** `dot_zshrc` 不被部署

#### Scenario: bash 設定在 macOS 不部署
- **WHEN** chezmoi apply 在 macOS 執行
- **THEN** `dot_bashrc` 不被部署

#### Scenario: Windows 部署 bash 與 shell_common 的 Windows 片段
- **WHEN** chezmoi apply 在 Windows 執行
- **THEN** `dot_bashrc` 與 `dot_shell_common` 被部署，內容由 `bashrc/windows` 與 `shell-common/windows` 片段渲染（`.chezmoiignore.tmpl` 不排除這兩者）

#### Scenario: Repo 基礎建設不被部署（位於 source root 之外）
- **WHEN** chezmoi apply 在任何環境執行
- **THEN** `.claude/`、`openspec/`、`docs/`、`tests/`、`tools/`、`README.md` 等位於 `home/` 之外，不在 chezmoi source state 中，故不被部署
