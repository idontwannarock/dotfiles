# statusline-git-diff-stats Specification

## Purpose
規範 statusline 如何呈現工作目錄未提交變更的規模:資料取自 `git diff --shortstat`,以 `+N -M` 接在分支名稱之後顯示,並在無變更或單邊為零時省略對應的數字。
## Requirements
### Requirement: Display git insertions and deletions
The statusline SHALL display the number of insertions and deletions from `git diff --shortstat` next to the branch name.

#### Scenario: Uncommitted changes exist
- **WHEN** the working directory has uncommitted changes with insertions and deletions
- **THEN** the display shows `branch* +N -M` after the directory name

#### Scenario: No changes
- **WHEN** `git diff --shortstat` returns empty
- **THEN** only the branch name and dirty mark are shown (no +/- stats)

#### Scenario: Only insertions or only deletions
- **WHEN** changes contain only insertions or only deletions
- **THEN** only the non-zero stat is shown (e.g., `+5` without `-0`)

