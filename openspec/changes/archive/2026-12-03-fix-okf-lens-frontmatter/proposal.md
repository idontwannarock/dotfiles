## Why

全 repo 對照程式碼盤點後，OKF bundle 有三處與 `okf-bundle-conventions` 不符：

- 7 個 review lens 檔沒有 frontmatter。
- 非 root 的 `review-lenses/index.md` 帶了 `okf_version`。
- root `index.md` 漏列 `cross-model-counterparts.md`。

補 frontmatter 時發現：lens 的 `title` 是 `Lens: comments`，含冒號。嚴格的 YAML parser 會拒絕未加引號的值，與 `reference-codex-skill-yaml-strict` 記錄的 Codex 行為相同。spec 只要求 `description` 加引號，沒有涵蓋 `title`。

另有 `run_onchange_install-03-claude-config.ps1.tmpl` 的 `claude plugin marketplace remove … 2>&1` 在 `Stop` 下沒有包 `Continue`／`Stop`，違反 `claude-config` 已有的要求。

## What Changes

- 7 個 lens 檔補 `type: Principle`、加引號的 `title` 與 `description`。
- `review-lenses/index.md` 刪除 frontmatter。
- root `index.md` 新增 `cross-model-counterparts.md` 條目。
- `okf-bundle-conventions`：`title` 含冒號時必須加引號；`index.md` 可以用一兩句說明使用者與相鄰目錄樹的存在。
- `install-03-claude-config.ps1.tmpl` 為 `marketplace remove` 包上 `Continue`／`Stop`。這會讓腳本在每台 Windows 機器重跑一次（冪等）。

## Capabilities

### Modified Capabilities

- `okf-bundle-conventions`：`title` 引號規則；`index.md` 可說明存在性。

## Impact

- 不改 `claude-config` spec：它已要求此包夾，這次是讓程式碼符合。
- lens 檔由 reviewer agent 以路徑讀取，補 frontmatter 不影響派工。`tests/review-lens-refs.test.sh` 通過。
