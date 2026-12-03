## MODIFIED Requirements

### Requirement: A mirror workflow re-hosts the messy-upstream tools
The repository SHALL contain a GitHub Actions workflow `.github/workflows/mirror-externals.yml` that handles the tools Renovate cannot track directly. These two — vim and dos2unix — SHALL be re-hosted to this repo's own GitHub Releases. The workflow SHALL run on a weekly schedule and SHALL also be manually triggerable via `workflow_dispatch`. Each tool SHALL be handled by an independent job so that one tool's failure does not block the others.

#### Scenario: Workflow exists with both triggers
- **WHEN** `.github/workflows/mirror-externals.yml` is read
- **THEN** it declares a `schedule` (weekly) trigger and a `workflow_dispatch` trigger, and contains a separate job for each of vim and dos2unix

#### Scenario: Jobs are independent
- **WHEN** one tool's job fails (e.g. a checkver scrape breaks)
- **THEN** the other tools' jobs still run to completion

### Requirement: Each tool's upstream version is detected automatically
Each job SHALL determine the latest upstream version using that tool's real version feed: vim from the latest `vim/vim-win32-installer` GitHub release tag; dos2unix by scraping the waterlander page for `Stable version:\s+([\d.]+)`.

#### Scenario: Version comes from the tool's real feed
- **WHEN** the vim job runs
- **THEN** it reads the newest `vim/vim-win32-installer` release tag as the target version

#### Scenario: A scrape failure fails loudly
- **WHEN** an HTML/text version source (the dos2unix page) cannot be parsed
- **THEN** the job fails with a non-zero status rather than publishing or pinning a wrong version

### Requirement: Upstream artifacts are repackaged into chezmoi-friendly assets
Each job SHALL normalize its upstream artifact so chezmoi can consume it and so no version string is embedded in an on-disk path. vim SHALL be repackaged so the versioned `vimXX/` runtime directory is renamed to a stable `current/`. dos2unix SHALL be reduced to the single `dos2unix.exe`.

#### Scenario: vim runtime dir is version-stable
- **WHEN** the vim mirror asset is extracted
- **THEN** the runtime directory is named `current`, with no MAJOR.MINOR version in its name
