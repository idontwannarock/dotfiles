## 1. 共用 body 與 wrapper

- [x] 1.1 移動 SKILL 主檔與 references 到 `home/.chezmoitemplates/skills/`，新增兩端 SKILL 與 references wrapper
- [x] 1.2 Claude 端渲染結果與 origin/main 的檔案逐行比對，只剩 description 引號差異
- [x] 1.3 `.chezmoiignore.tmpl` 新增 `.codex/skills/confluence-team-doc/.local`
- [x] 1.4 memory 步驟用 `memDir` name-map 指向各端的 memory 目錄；Claude 端句子不變

## 2. 其他 Claude-only 敘述

- [x] 2.1 `home/dot_codex/skills/dev-workflow/SKILL.md.tmpl` 的 `teamDoc` 與 `teamDocGap` 改為具備 skill 的敘述，並用 `$` 寫法
- [x] 2.2 `context/principles.md` 的兩處範例改為現況下仍成立的寫法
- [x] 2.3 `workflow-instructions` 的「工具端無 confluence-team-doc skill」場景範例改寫（見 delta）
- [x] 2.4 `docs/codex-cli.md` 補兩句：`.local/space.md` 要在每台機器建立；`twg` 環境變數的 Codex 端狀態未驗證

## 3. 驗證

- [x] 3.1 兩端 wrapper 以 `chezmoi execute-template` 渲染，無 `{{` 或 `<no value>` 殘留
- [x] 3.2 Codex frontmatter 以 strict YAML 解析
- [x] 3.3 `tests/skill-name-map-axis.test.sh` 與其他 skill 相關 tests 通過
- [x] 3.4 `openspec validate team-doc-codex`，archive 後 `openspec validate --all`
