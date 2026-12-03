## Context

這個 change 只修正「事實與現況不符」。重複、結構與缺漏留給後續批次。

## Decisions

- **只改現況不符的句子。** 規則本身仍成立的要求（例如 repo slug 取自 `dirname(git-common-dir)`）保留，只拿掉 `.bare` 場景。
- **用 delta spec 修改 spec。** 每個 MODIFIED 要求都附完整內容。
- **`verify-done` 的規則不丟失。** 它已成為 `user-system-prompt.md` 的 *Evidence before assertions*。spec 以 REMOVED 記錄去向。
- **歷史敘述保留。** `template-render-ci` 的失敗案例是真實歷史，只加註該腳本已退役。

## Risks

- 手寫 delta 容易與主 spec 的原文不一致。用腳本從主 spec 抽出原文再做替換，替換不到就中止。
