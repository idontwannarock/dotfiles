# `mermaid-ascii` 設計備忘

- **為什麼不全域安裝。** `beautiful-mermaid` 只是函式庫，沒有 CLI。全域裝了也沒有指令可以叫，
  所以 `npm_install` 的守衛用不上。腳本改成在第一次執行時，把套件裝進自己的目錄。
  版本寫死在腳本的 `VERSION`；要升級就改這個值。
- **標籤只能用 ASCII。** 函式庫把一個中文字算成一格寬，但終端機會畫成兩格寬，所以框線會歪。
  上游 issue：lukilabs/beautiful-mermaid#119、#122。寫法是：圖上的標籤用英文；概念太長就標
  `(1)`、`(2)`，再在圖下面用中文解釋。
- **標號用 `(1)`，不用 `[1]`。** `A[Auth [1]]` 會被截成 `Auth [1`，加引號也一樣。
- **Confluence 要加 `--ascii`。** Confluence code block 的字型畫框線字元（`┌─┐`）時寬度不固定，
  框線會對不齊。`--ascii` 改用 `+`、`-`、`|` 來畫。
- **選項跟函式庫一對一。** `--ascii`、`--padding-x`、`--padding-y`、`--box-border-padding`、
  `--color-mode`、`--theme <json>` 直接對應 `renderMermaidASCII` 的選項，說明寫在腳本開頭。
  圖太寬時，先把 `flowchart LR` 改成 `flowchart TD`；還是太寬，再調小 `--padding-x`。
- **第一行要單獨寫圖的類型。** `graph LR; A --> B` 這種寫在同一行的格式會報錯；要寫成
  `graph LR` 再換行。
