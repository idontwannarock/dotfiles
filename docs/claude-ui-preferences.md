# Claude Code 的 UI 偏好

`dot_claude/modify_settings.json.sh.tmpl` 寫入的 UI 設定，目的是降低介面雜訊。設定的清單與值以該檔為準；本文只記檔案裡看不出來的理由與同步不到的項目。

Workflows 有三道關：`permissions.deny` 已移除 `Workflow` 工具（第一道），
`enableWorkflows = false` 關總開關（第二道），`workflowKeywordTriggerEnabled = false`
關 `ultracode` 關鍵字觸發（第三道）。後兩道是保險：將來若把 `Workflow` 移出 deny，
不會意外恢復。

`dialogExpiry = "never"`：預設 5m 會讓無人回應的遠端對話框自動解為「取消/拒絕」。
遠端操作時人常常不在螢幕前，那會讓執行結果不如預期。程式碼的「最嚴格值」對照表
也把 `never` 列為最保守選項。代價是沒人回答時 session 會一直掛著等。

`remoteControl.shareHostProfile = "basic"`：註冊時回報 OS、CPU 架構與偵測到的開發
工具，不報 MCP server 名稱（那是 `"full"`）。純描述性欄位，不影響功能：
`machine_name` / `machine_id` / `directory` / `branch` / `git_repo_url` 是分開送的，
一律照送，設 `"off"` 也認得出這台機器。

**同步不到的項目**：`copyOnSelect`、`copyFullResponse`、`respectGitignore`、`editorMode`、
`theme` 存在 `~/.claude.json`（runtime global config），不屬於 `settings.json` schema。
這些只能在每台機器用 `/config` 手動設定。
