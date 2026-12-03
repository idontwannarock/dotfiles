## Decisions

- Keep the name `statusline-native-data`. A new capability would add a third statusline spec and break references in archived changes.
- Describe what the code does today, not what the old spec said. Source: `tools/statusline/statusline.go` (`getGitInfo`, `formatRateLimit`, `formatResetTime`, the line-1 assembly) and `statusline_test.go` (`TestGetGitInfoAheadBehind`).
