# `sdkupdate` 設計備忘

SDKMAN 沒有 scoop `update` 那種「原地升級」指令：`sdk upgrade` 只印出落後清單不動手，
`sdk install <candidate>` 則直接跳到全域最新版。`sdkupdate` 補的就是中間那一段。

版本線的規則、`set -u`、fd 3 迴圈、還原預設版本、bash 3.2 相容性，都以腳本本身與它的註解為準：`home/dot_local/bin/executable_sdkupdate`。

**已知的保守誤判。** 廠商在同一個 major 內改版號格式時，flavor 會跟著變，該筆就不會
被提示。目前已知 GraalVM CE 的 `25.0.2-graalce`（flavor `-graalce`）配不上
`25.3.4+1.r25-graalce`（flavor `.r-graalce`）。寧可漏報也不要把不同產品線當成升級目標。
