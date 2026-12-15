## 1. Skill

- [x] 1.1 `reference/removals.tsv`：24 條與理由
- [x] 1.2 `scripts/retire.sh`：`list`、`apply`、`sources`，路徑檢查，垃圾桶，`done.tsv`
- [x] 1.3 `SKILL.md`

## 2. 收斂 `.chezmoiremove`

- [x] 2.1 移出 24 條，gpg 區塊保留 keepalive 三條
- [x] 2.2 檔頭寫明判準
- [x] 2.3 `chezmoi-author` 退役段補判準

## 3. 驗證

- [x] 3.1 `tests/retire-leftovers.test.sh`（sh 與 bash）
- [x] 3.2 Windows Git Bash 實測 `AppData/Roaming`、`AppData/Local`、`.local/bin`
- [x] 3.3 `openspec validate --all`
