---
name: retire-leftovers
description: "Use when asked to clean up retired leftovers on this machine, or after a chezmoi apply when old files from retired features still sit in the home directory. Lists inert leftovers from this repo's list and any extra lists this machine names, then moves the ones the user confirms into a trash folder."
---

# Retire leftovers

`home/.chezmoiremove` holds only targets that conflict with current behavior.
Inert leftovers (data dirs, unused binaries, config nobody reads) live in
`reference/removals.tsv`. Nothing removes them automatically. This skill does,
one machine at a time, after the user confirms.

## Steps

1. Run `scripts/retire.sh list`. It prints path, size and reason for each
   leftover that exists on this machine and is not recorded as done.
2. Show the list to the user. Do not move anything yet.
3. After the user confirms, run `scripts/retire.sh apply --all`, or
   `scripts/retire.sh apply <path>...` for the paths the user kept.
4. Report what moved and the trash path. The user empties the trash by hand.

## Local files

Both live in `~/.agent/local/retire/`. Chezmoi does not manage them.

- `sources`: one path per line to an extra removal list (TSV, same format as
  `reference/removals.tsv`). A workspace outside this repo uses this to bring
  its own list. This repo's list is always read.
- `done.tsv`: one line per move: date, source list, path, trash path. A path
  recorded here is not offered again.
- `trash/<timestamp>/<path>`: where `apply` moves files. Nothing is deleted.

## Rules

- Do not run `apply` before the user has seen the list.
- Add a leftover to `reference/removals.tsv`, not to `home/.chezmoiremove`,
  unless it would load, run or mislead. See the header of `home/.chezmoiremove`.
- The script rejects absolute paths, `..`, `~`, globs and its own state dir.
