## 1. 內容

- [x] 1.1 7 個 lens 檔補 frontmatter（`title` 加引號）
- [x] 1.2 `review-lenses/index.md` 刪 frontmatter
- [x] 1.3 root `index.md` 補 `cross-model-counterparts.md`
- [x] 1.4 `install-03-claude-config.ps1.tmpl` 包 `Continue`／`Stop`

## 2. Spec

- [x] 2.1 `okf-bundle-conventions`：`title` 引號、`index.md` 存在性說明

## 3. 驗證

- [x] 3.1 以 `yaml.safe_load` 解析 `~/.agent/reference/` 下所有 frontmatter
- [x] 3.2 `sh tests/review-lens-refs.test.sh`
- [x] 3.3 以 `--override-data` 在 Linux 渲染 Windows 腳本，確認包夾位置
- [x] 3.4 `openspec validate --all`
