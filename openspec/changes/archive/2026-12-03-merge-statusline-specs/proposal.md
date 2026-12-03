## Why

Two statusline specs split one segment. `statusline-git-diff-stats` held `+N -M`. `↑N ↓N` (ahead/behind, #241) and the dirty mark `*` had no spec. Checking the code also showed that the two rate-limit requirements in `statusline-native-data` were wrong: they say the reset time shows only at 80% usage, as `HH:MM` or `Mon`. The code (`formatRateLimit`, `formatResetTime`) always shows the time left, as `3h11m` or `2d4h`.

## What Changes

- Move the diff-stat requirement into `statusline-native-data` and remove `statusline-git-diff-stats`.
- Add requirements for the dirty mark and for `↑N ↓N`.
- Rewrite the two rate-limit requirements to match the code.

## Capabilities

### Modified Capabilities

- `statusline-native-data`: gains the git segment; rate-limit format corrected.
- `statusline-git-diff-stats`: removed.

## Impact

- Specs only. The binary does not change. The name `native-data` now also covers git data. A rename is not possible without a new capability; the Purpose line says what the spec covers.
