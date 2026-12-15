## MODIFIED Requirements

### Requirement: pickup 完成後提議封存

`pickup` 對 `## Next steps` 的每一條 SHALL 區分三種狀態:**達成**(成功判準成立且有證據)、**不再適用**(使用者宣告,見下)、**未完成**(其餘一切)。`pickup` SHALL 在每一條都是達成或不再適用時執行收尾步驟:逐條列出狀態 —— 達成者附證據,不再適用者附使用者所述理由;將需要活過 lookup 的內容先行搬出;詢問使用者是否封存;確認後將檔案移入 `archive/` 子目錄。

「搬出」SHALL 涵蓋兩類:工作期間產生的**裁決** SHALL 先寫入 `~/.agent/memory/<repo-slug>/`;仍具價值的**耐久參考內容** SHALL 由活著的 artifact(後繼 handoff 或 memory)以**歸檔後**的絕對路徑 `~/.agent/handoffs/<repo-slug>/archive/<ID>.md` 指名,SHALL NOT 以當前路徑書寫 —— 以當前路徑寫成的引用會在建立它的同一步失效。

「不再適用」SHALL 只在使用者於本次 session 中明講、或於回答封存提問時指名該條,才成立。`pickup` SHALL NOT 由主題偏移、新計畫看似取代、或自己認為已無意義而推斷不再適用 —— 它可以在提問中提議,SHALL NOT 逕自採信。轉向本身(改了什麼、為什麼)是裁決,SHALL 先寫入 `~/.agent/memory/<repo-slug>/` 才 `mv`。

方向明顯改變且仍有未完成項時,`pickup` SHALL 問一次哪些仍適用,SHALL 點名各項,且 SHALL NOT 同時提及封存;答案處理完所有項目後才進入收尾。

詢問步驟 SHALL 在使用者有常設指示(per-repo memory 或本次 session 中明講)時省略。常設指示 SHALL 只取代詢問,SHALL NOT 取代證據列舉,SHALL NOT 使任何一條變成不再適用;提問 SHALL 點名所有提議視為不再適用的項目,讓使用者可逐項拒絕;其效力 SHALL 只及於剛完成的該份 handoff,SHALL NOT 及於同目錄的其他 handoff。

封存落點的 `<repo-slug>` SHALL 取自**解析到該檔的目錄**(即該 handoff 所屬的目標 repo),SHALL NOT 取自當前 repo 的 slug。

`pickup` SHALL NOT 自行判定 handoff 是否完成,SHALL NOT 在未確認且無常設指示的情況下移動或刪除任何 handoff,SHALL NOT 以 `rm` 處置。此收尾步驟 SHALL NOT 與 `finish-branch` 耦合。

#### Scenario: 全數達成時提議封存

- **WHEN** `## Next steps` 每一條都已達成其成功判準,且無常設指示
- **THEN** SHALL 逐條列出達成證據,並詢問使用者是否封存

#### Scenario: 轉向後不再適用的項目可封存

- **WHEN** pickup 途中方向改變,使用者明講某幾條不再適用,其餘已達成
- **THEN** SHALL 達成者列證據、不再適用者列使用者所述理由,轉向的原因先寫進 memory,再詢問是否封存

#### Scenario: 全部不再適用仍可封存

- **WHEN** 使用者明講所有條目都不再適用
- **THEN** SHALL 依上一個 scenario 處理,SHALL NOT 因為沒有任何一條達成而拒絕封存

#### Scenario: 不由主題偏移推斷不再適用

- **WHEN** session 轉去做別的事,使用者從未說過某條 step 不再適用
- **THEN** 該條 SHALL 維持未完成,SHALL NOT 被當成不再適用 —— 2026-08-03 有 session 以主題相似度判定完成並 `rm`,其中 2 份根本沒開始

#### Scenario: 轉向且仍有未完成項時問一次

- **WHEN** 方向明顯改變,且有條目既未達成也未被使用者宣告不再適用
- **THEN** SHALL 問一次哪些仍適用並點名各項,SHALL NOT 同時提及封存

#### Scenario: 有常設指示時不再詢問但仍列證據

- **WHEN** 使用者已有「證據列得出來就直接封存」之類的常設指示(per-repo memory 或本次 session 明講)
- **THEN** SHALL 照常逐條列出達成證據後直接封存,SHALL NOT 再問一次 —— 常設指示免除的是打擾,不是舉證責任

#### Scenario: 常設指示不使任何條目變成不再適用

- **WHEN** 常設指示生效,但使用者從未宣告某條不再適用
- **THEN** 該條 SHALL 維持未完成,SHALL NOT 封存

#### Scenario: 常設指示不及於鄰居

- **WHEN** 常設指示生效,且同目錄另有其他 handoff
- **THEN** SHALL 只封存剛完成的那一份,SHALL NOT 一併處置其他檔案

#### Scenario: 裁決先進 memory 才封存

- **WHEN** 本次工作產生了裁決或刻意留下的未決題
- **THEN** SHALL 先將其寫入 `~/.agent/memory/<repo-slug>/`,才執行 `mv` —— 歸檔後的檔案不再被任何 lookup 撿到

#### Scenario: 耐久參考以歸檔後路徑被指名

- **WHEN** 該 handoff 除了已完成的待辦之外,還含後續 session 仍需要的盤點、依賴圖或批次計畫
- **THEN** SHALL 由活著的 artifact 以 `~/.agent/handoffs/<repo-slug>/archive/<ID>.md` 指名之,SHALL NOT 以其當前(未歸檔)路徑書寫

#### Scenario: 使用者確認後封存

- **WHEN** 使用者確認封存
- **THEN** SHALL 將檔案移入 `~/.agent/handoffs/<repo-slug>/archive/<ID>.md`,SHALL NOT 刪除檔案

#### Scenario: 封存落點取自解析來源而非 cwd

- **WHEN** 該 handoff 是由跨 repo 回退掃描解析到的,其所屬 repo slug 與當前 repo slug 不同
- **THEN** SHALL 封存至**該 handoff 所屬 repo** 的 `archive/` 子目錄,SHALL NOT 落在當前 repo 的目錄下 —— 落錯目錄等於讓檔案從唯一有人會找的位置消失

#### Scenario: 使用者不封存

- **WHEN** 使用者拒絕或未回應封存提議
- **THEN** 檔案 SHALL 留在原位

#### Scenario: 未全數達成時不提封存

- **WHEN** `## Next steps` 尚有既未達成、也未被使用者宣告不再適用的項目
- **THEN** SHALL NOT 提及封存

#### Scenario: 封存項不被 pickup 撿到

- **WHEN** `pickup` 解析 handoff 檔(Exact ID / slug glob / date prefix / latest mtime)
- **THEN** `archive/` 子目錄下的檔案 SHALL NOT 被納入候選 —— 解析僅 glob `<repo-slug>/*.md`
