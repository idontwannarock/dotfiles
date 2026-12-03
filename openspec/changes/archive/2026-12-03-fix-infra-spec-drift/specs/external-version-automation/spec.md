## MODIFIED Requirements

### Requirement: Renovate config detects external version pins
The repository SHALL contain a root `renovate.json` with a custom regex manager that targets `home/.chezmoiexternal.toml` and `home/run_install-00-opt-archives.ps1.tmpl` and extracts the current version from each annotated pin. The config SHALL pass `renovate-config-validator`.

#### Scenario: Config validates
- **WHEN** `npx --yes renovate-config-validator` runs against `renovate.json`
- **THEN** it reports the config as valid with no errors

#### Scenario: Manager scopes only the two pin files
- **WHEN** Renovate evaluates its custom manager `managerFilePatterns`
- **THEN** the pattern matches `home/.chezmoiexternal.toml` and `home/run_install-00-opt-archives.ps1.tmpl`, and no other file

### Requirement: Annotations do not change the deployed externals
Adding the annotation and exclusion comments SHALL NOT change which externals chezmoi deploys. Every external's `url`, `path`, and version SHALL be identical before and after this change; the only difference in the chezmoi-rendered output SHALL be added `#` comment lines (which the TOML parser ignores).

#### Scenario: Only comment lines differ in the rendered output
- **WHEN** `home/.chezmoiexternal.toml` is rendered by chezmoi before and after the change
- **THEN** every differing line is an added `#` comment, and no `[...]` table, `url`, or `path` line changes

### Requirement: External bump PRs are validated by a required CI check
The repository SHALL contain a workflow `.github/workflows/validate-externals.yml`
that runs on every pull request to `main` and reports a single stable status check
(the branch-protection required check). To avoid blocking unrelated PRs, the workflow
SHALL use an always-run gate: it SHALL detect whether the PR changed
`home/.chezmoiexternal.toml` or `home/run_install-00-opt-archives.ps1.tmpl`, and if not the gate SHALL report success immediately
without running the validation steps. When a relevant file changed, the workflow
SHALL, on each of ubuntu/macos/windows, render both files with
chezmoi and confirm every rendered download `url` resolves (HTTP success,
non-empty). Any failure SHALL fail the required check.

#### Scenario: An unrelated PR passes the gate instantly
- **WHEN** a PR that does not touch the externals file is opened against `main`
- **THEN** the `validate-externals` gate reports success without running the render/URL steps, so the PR is not blocked

#### Scenario: A bump with a dead URL fails the gate
- **WHEN** a PR bumps a pin to a version whose download URL returns a non-success status on any OS
- **THEN** the render/URL step fails and the required gate check fails
