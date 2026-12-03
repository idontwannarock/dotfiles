## 1. Spec 與文件

- [x] 1.1 修正 8 份 spec 的要求與 scenario（`specs/<capability>/spec.md`）
- [x] 1.2 `chezmoi-author` skill 的 log 表格改為含秒數的 END banner
- [x] 1.3 `test-tools-build.yml` 的註解改為符合實際的說法

## 2. 驗證

- [x] 2.1 `openspec validate fix-infra-spec-drift`
- [x] 2.2 `openspec archive -y fix-infra-spec-drift`
- [x] 2.3 `openspec validate --all` 顯示 0 failed
- [x] 2.4 `git diff` 的 `openspec/specs/` 只含預期的行
