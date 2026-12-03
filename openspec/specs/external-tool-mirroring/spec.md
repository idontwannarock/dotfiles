# external-tool-mirroring Specification

## Purpose
規範上游發布形式雜亂的工具如何經 mirror workflow 重新打包成 chezmoi 可用的 release asset:自動偵測上游版本、重新封裝、記錄來源,並以可審閱的 PR 升版,不自動套用。
## Requirements
### Requirement: A mirror workflow re-hosts the messy-upstream tools
The repository SHALL contain a GitHub Actions workflow `.github/workflows/mirror-externals.yml` that handles the tools Renovate cannot track directly. These two — vim and dos2unix — SHALL be re-hosted to this repo's own GitHub Releases. The workflow SHALL run on a weekly schedule and SHALL also be manually triggerable via `workflow_dispatch`. Each tool SHALL be handled by its own leg of one matrix job (`matrix.tool: [vim, dos2unix]`, `fail-fast: false`) so that one tool's failure does not block the others.

#### Scenario: Workflow exists with both triggers
- **WHEN** `.github/workflows/mirror-externals.yml` is read
- **THEN** it declares a `schedule` (weekly) trigger and a `workflow_dispatch` trigger, and its `mirror` job runs a matrix over `vim` and `dos2unix`

#### Scenario: Matrix legs are independent
- **WHEN** one tool's matrix leg fails (e.g. a checkver scrape breaks)
- **THEN** the other tools' legs still run to completion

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

### Requirement: Mirror releases are versioned and record provenance
Each published release SHALL use a version-bearing tag `mirror-<tool>-<version>` and version-bearing asset filenames so the download URL is stable and self-describing. Because a repackaged asset's bytes differ from the upstream file, each release's notes SHALL record the upstream source URL, the upstream version, and the sha256 checksum of the upstream file.

#### Scenario: Release is tagged and traceable
- **WHEN** a new mirror release is published for a tool
- **THEN** its tag is `mirror-<tool>-<version>` and its notes contain the upstream URL, upstream version, and the upstream file's sha256

#### Scenario: Re-runs are idempotent
- **WHEN** a job runs and `mirror-<tool>-<version>` already exists as a release
- **THEN** it does not republish the release and does not open a duplicate PR

### Requirement: Bumps arrive as reviewable PRs, never auto-applied
A job SHALL, when it mirrors a version newer than the current
pin, open a pull request that edits only that tool's pin, labelled `dependencies`,
one PR per tool. To let the PR pass through the same `validate-externals` required
check as Renovate's PRs, the mirror workflow SHALL create these PRs using a personal
access token (`secrets.MIRROR_PAT`) when that secret is set, and the default `GITHUB_TOKEN` when it is not. A PR created with `GITHUB_TOKEN` does not trigger further workflows, so the check does not run on it. Each PR SHALL enable GitHub auto-merge with squash so
it merges once the validate check passes. The job SHALL NOT merge the PR directly
without the check. Deployment to a machine SHALL still require a manual `chezmoi apply`
after merge.

#### Scenario: A newer mirror opens a pin PR that auto-merges on green
- **WHEN** a job publishes a mirror release whose version differs from the pin and `MIRROR_PAT` is set
- **THEN** it opens a `dependencies`-labelled PR via `secrets.MIRROR_PAT` and enables squash auto-merge, which completes only after `validate-externals` succeeds

#### Scenario: Without MIRROR_PAT the PR does not auto-merge
- **WHEN** the `MIRROR_PAT` secret is unset or its PAT has expired, and a job opens a pin PR
- **THEN** the PR is created with `GITHUB_TOKEN`, the `validate-externals` check does not run on it, auto-merge does not engage, and the PR waits for a manual merge

#### Scenario: Up-to-date pin opens no PR
- **WHEN** the current pin already equals the newest mirrored version
- **THEN** the job opens no PR

#### Scenario: The PR triggers the validate check
- **WHEN** the mirror PR is created with `MIRROR_PAT`
- **THEN** the `validate-externals` workflow runs on it (a `GITHUB_TOKEN`-created PR would not trigger it)

