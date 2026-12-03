## MODIFIED Requirements

### Requirement: 團隊文件步驟的顯性退化
當執行前提不滿足時，此步驟 SHALL 明說原因並停下該步驟，SHALL NOT 靜默消失，亦 SHALL NOT 停下整條流程。各端能力與目標支援度的陳述 SHALL 出現在它所限制的執行指令**之前**，SHALL NOT 置於其後。

#### Scenario: 工具端無 confluence-team-doc skill
- **WHEN** 當前工具端沒有 `confluence-team-doc` skill（例如尚未部署該 skill 的工具端）
- **THEN** 流程說明 SHALL 仍呈現此步驟的存在，並明說本端無對應能力、需於具備該能力的工具端執行
- **AND** SHALL NOT 以條件式渲染讓此步驟在該端整段消失

#### Scenario: 目標為尚未支援的 space
- **WHEN** `Doc Target` 指向 `confluence-team-doc` 尚未支援的 Confluence space
- **THEN** Claude SHALL 明說該 space 尚未支援、需先泛化 `confluence-team-doc` 的座標
- **AND** SHALL NOT 嘗試以團隊 space 的座標寫入其他 space
- **AND** SHALL 繼續執行 `finish-branch`，SHALL NOT 停在該步驟

#### Scenario: 能力陳述先於執行指令
- **WHEN** 流程說明同時包含「交給 `confluence-team-doc` 執行」與「本端是否具備該能力」兩項敘述
- **THEN** 能力敘述 SHALL 排在執行指令之前
- **AND** SHALL NOT 讓渲染後的順序變成先下達指令、後才否定其可行性

