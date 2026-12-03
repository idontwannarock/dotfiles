## MODIFIED Requirements

### Requirement: A mirror workflow re-hosts the messy-upstream tools
The repository SHALL contain a GitHub Actions workflow `.github/workflows/mirror-externals.yml` that handles the tools Renovate cannot track directly. These two — vim and dos2unix — SHALL be re-hosted to this repo's own GitHub Releases. The workflow SHALL run on a weekly schedule and SHALL also be manually triggerable via `workflow_dispatch`. Each tool SHALL be handled by its own leg of one matrix job (`matrix.tool: [vim, dos2unix]`, `fail-fast: false`) so that one tool's failure does not block the others.

#### Scenario: Workflow exists with both triggers
- **WHEN** `.github/workflows/mirror-externals.yml` is read
- **THEN** it declares a `schedule` (weekly) trigger and a `workflow_dispatch` trigger, and its `mirror` job runs a matrix over `vim` and `dos2unix`

#### Scenario: Matrix legs are independent
- **WHEN** one tool's matrix leg fails (e.g. a checkver scrape breaks)
- **THEN** the other tools' legs still run to completion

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
