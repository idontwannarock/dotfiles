## MODIFIED Requirements

### Requirement: Messy-upstream tools are mirrored, not Renovate-tracked
Tools whose upstream detection or on-disk layout is messy — vim and dos2unix — SHALL NOT receive a Renovate bump-enabling annotation. Instead, each SHALL be mirrored to this repo's own GitHub Releases by the `external-tool-mirroring` workflow, and its external in `home/.chezmoiexternal.toml` SHALL point at that mirror release. Each SHALL carry a short `# renovate: ignore` comment recording that it is mirrored by `mirror-externals.yml`. Renovate SHALL NOT open bump PRs for these pins (the mirror workflow opens them instead). ffmpeg is NOT in this set — it is a directly-annotated Renovate pin.

#### Scenario: vim's wrapper coupling is resolved by mirroring
- **WHEN** the `vim` pin and its `.cmd` wrappers are read
- **THEN** the pin carries a mirror `# renovate: ignore` comment and points at a `mirror-vim-*` release, and the wrappers reference the version-stable `current` runtime directory rather than a `vimXX` name

#### Scenario: Renovate opens no PR for a mirrored tool
- **WHEN** Renovate scans `home/.chezmoiexternal.toml`
- **THEN** the vim and dos2unix pins receive no bump annotation and no Renovate PR
