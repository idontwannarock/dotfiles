## MODIFIED Requirements

### Requirement: Display worktree information
The statusline SHALL prefix the branch name with `🌿` when the `worktree` field is present in JSON stdin. The statusline SHALL NOT print the worktree name separately, because git derives that name from the branch and printing both repeats it.

#### Scenario: Active worktree
- **WHEN** `worktree.name` is "my-feature" and the branch is `my-feature`
- **THEN** the statusline displays `🌿my-feature` once, as the branch segment

#### Scenario: No worktree
- **WHEN** `worktree` field is absent
- **THEN** the branch is shown without the `🌿` prefix

## REMOVED Requirements

### Requirement: Display session cost from native data

**Reason**: #144(8eadf32)把 statusline 收成一行,移除 session id、時長與成本;實測沒有人讀。

**Migration**: 無。`cost` 欄位不再讀取。

### Requirement: Use native session duration

**Reason**: #144 移除時長顯示,`formatDuration()` 一併刪除。

**Migration**: 無。

### Requirement: Second line layout

**Reason**: #144 之後 statusline 只有一行,rate limit 移到同一行。

**Migration**: rate limit 的顯示規則仍在「Display 5-hour rate limit」與「Display 7-day rate limit」兩個要求。
