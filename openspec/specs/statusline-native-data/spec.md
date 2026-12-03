# statusline-native-data Specification

## Purpose
規範 statusline 呈現什麼、資料取自哪裡：原生 JSON stdin 的 context 百分比、5 小時/7 天 rate limit 與 worktree 標記，以及分支旁的 git 資訊（未提交變更標記 `*`、與 upstream 的 `↑N ↓N`、未提交變更的 `+N -M`）。名稱保留 `native-data`，git 資訊也歸這份 spec。
## Requirements
### Requirement: Use native context window percentage
The statusline SHALL use `context_window.used_percentage` from JSON stdin instead of manually calculating from token counts. When `used_percentage` is null, the statusline SHALL fall back to 0.

#### Scenario: Normal context display
- **WHEN** JSON stdin contains `context_window.used_percentage` of 42
- **THEN** the statusline displays `42%` with the corresponding progress bar

#### Scenario: Null percentage early in session
- **WHEN** `context_window.used_percentage` is null
- **THEN** the statusline displays `0%` with an empty progress bar

### Requirement: Display 5-hour rate limit from native data
The statusline SHALL display `rate_limits.five_hour.used_percentage`, rounded to the nearest integer, as `5h: X%`. When `resets_at` is present and greater than 0, the statusline SHALL append ` ⟳ <remaining>`, the time left until that epoch second, at every usage level. `<remaining>` SHALL be `now` once the time has passed, `Nm` under one hour, `HhMm` under one day, and `DdHh` otherwise.

#### Scenario: Normal 5-hour rate limit
- **WHEN** `rate_limits.five_hour.used_percentage` is 23.5 and `resets_at` is 3 hours 11 minutes ahead
- **THEN** the statusline displays `5h: 24% ⟳ 3h11m`

#### Scenario: Reset time has passed
- **WHEN** `resets_at` is in the past
- **THEN** the statusline displays `5h: X% ⟳ now`

#### Scenario: No reset time
- **WHEN** `rate_limits.five_hour` has no `resets_at`
- **THEN** the statusline displays `5h: X%` with no `⟳` part

#### Scenario: Rate limits absent
- **WHEN** `rate_limits` field is not present in JSON stdin
- **THEN** the rate limit section is omitted from the statusline

### Requirement: Display 7-day rate limit from native data
The statusline SHALL display `rate_limits.seven_day.used_percentage`, rounded to the nearest integer, as `7d: X%`, with the same ` ⟳ <remaining>` suffix rule as the 5-hour limit. When both limits are present, one `⏳` SHALL precede the 5-hour entry and `│` SHALL separate the two entries.

#### Scenario: Normal 7-day rate limit
- **WHEN** `rate_limits.seven_day.used_percentage` is 41.2 and `resets_at` is 2 days 4 hours ahead
- **THEN** the statusline displays `7d: 41% ⟳ 2d4h`

#### Scenario: Both limits present
- **WHEN** both `five_hour` and `seven_day` are present
- **THEN** the statusline displays `⏳ 5h: 24% ⟳ 3h11m │ 7d: 41% ⟳ 2d4h`

### Requirement: Display worktree information
The statusline SHALL prefix the branch name with `🌿` when the `worktree` field is present in JSON stdin. The statusline SHALL NOT print the worktree name separately, because git derives that name from the branch and printing both repeats it.

#### Scenario: Active worktree
- **WHEN** `worktree.name` is "my-feature" and the branch is `my-feature`
- **THEN** the statusline displays `🌿my-feature` once, as the branch segment

#### Scenario: No worktree
- **WHEN** `worktree` field is absent
- **THEN** the branch is shown without the `🌿` prefix

### Requirement: Mark uncommitted changes
The statusline SHALL show a red `*` after the branch name when `git status --porcelain=v2 --branch` lists any entry other than a `#` header line. Untracked files count as entries.

#### Scenario: Dirty working tree
- **WHEN** the working directory has a modified or untracked file
- **THEN** the branch segment is followed by `*`

#### Scenario: Clean working tree
- **WHEN** `git status --porcelain=v2 --branch` prints only `#` lines
- **THEN** no `*` is shown

### Requirement: Display ahead and behind counts against the upstream
The statusline SHALL show `↑N` after the dirty mark when HEAD has N commits its upstream lacks, and `↓M` after that when the upstream has M commits HEAD lacks. A count of zero SHALL be omitted. A branch without an upstream SHALL show neither. The counts compare against the last fetch; the statusline SHALL NOT run `git fetch`.

#### Scenario: Ahead only
- **WHEN** HEAD has 2 commits the upstream lacks and the upstream has none HEAD lacks
- **THEN** the statusline shows `↑2` and no `↓`

#### Scenario: Diverged
- **WHEN** HEAD is 2 ahead and 1 behind
- **THEN** the statusline shows `↑2 ↓1`, in that order

#### Scenario: In sync or no upstream
- **WHEN** HEAD equals its upstream, or the branch has no upstream
- **THEN** the statusline shows neither `↑` nor `↓`

### Requirement: Display git insertions and deletions
The statusline SHALL display the number of insertions and deletions from `git diff --shortstat` after the ahead and behind counts, as `+N -M`.

#### Scenario: Uncommitted changes exist
- **WHEN** the working directory has uncommitted changes with insertions and deletions
- **THEN** the display shows `branch* +N -M` after the directory name

#### Scenario: No changes
- **WHEN** `git diff --shortstat` returns empty
- **THEN** only the branch name and dirty mark are shown (no +/- stats)

#### Scenario: Only insertions or only deletions
- **WHEN** changes contain only insertions or only deletions
- **THEN** only the non-zero stat is shown (e.g., `+5` without `-0`)

