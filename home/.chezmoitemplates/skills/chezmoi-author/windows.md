# Chezmoi Author — Windows Reference

Read this when editing `.ps1`/`.ps1.tmpl`, `Documents/`, `bashrc/windows`, `run_after_modify-codex-config.ps1.tmpl`, or anything else that touches Windows provisioning / Git Bash. Cross-platform conventions live in the main `SKILL.md`.

## Install Scripts

- File extension: `.ps1.tmpl`
- **Tool source: `.chezmoiexternal.toml`, NOT Scoop.** Every managed tool has moved off Scoop onto GitHub Releases / official CDNs, landing in `~/.local/bin` (single binaries) or `~/.local/opt` (stateful app bundles). Adding a new tool means adding an external entry plus a `# renovate:` annotation — not a `scoop install`.
- `Install-ScoopPackage` and bare `scoop install` MUST NOT appear in any `run_*` script. `install-cli-tools` installs only `twg` on Windows; every other former package comes from `.chezmoiexternal.toml`. Do not restore the old scoop installs.
- The **GUI app** list is maintained in an external [gist](https://gist.github.com/idontwannarock/cef42b856b878e718a2e402eb8e5d7e1), not in this repo. Scoop's only residual role here is the interactive update helper `home/dot_local/bin/scoop-interactive-update.ps1`; do not add a scoop app list or `scoop import` back into the repo.

## sh Interpreter (git-bash detection)

Windows `sh` interpreter points to Git for Windows' `bin/bash.exe`, **detected** (not hardcoded to scoop) from an ordered candidate list of known install roots, first whose `bin/bash.exe` exists wins — non-scoop first, scoop last for back-compat:
1. `~/.local/opt/git/bin/bash.exe` (PortableGit)
2. `C:\Program Files\Git\bin\bash.exe` (winget / official installer)
3. `~/scoop/apps/git/current/bin/bash.exe` (scoop)

Never resolve via PATH (`where bash` / `lookPath`) — that picks WSL `C:\Windows\System32\bash.exe` (can't handle the Windows tmp paths chezmoi passes) or the wrong `usr/bin/bash.exe`.

Use `bin/bash.exe`, NOT `usr/bin/bash.exe`:
- `bin/bash.exe` is a wrapper that sets `MSYSTEM` then exec's the real bash; works when invoked from a non-MSYS parent (PowerShell, chezmoi)
- `usr/bin/bash.exe` is the real bash directly — coreutils DLLs fail to load from a non-MSYS parent

Detection lives in `.chezmoi.toml.tmpl` `[interpreters.sh]` (Go `stat` static list, render-time) and `run_onchange_before_patch-chezmoi-config.ps1.tmpl` (PowerShell self-heal, same list + a `HKLM/HKCU\SOFTWARE\GitForWindows\InstallPath` registry probe for non-default install dirs). The same candidate roots are mirrored in `dot_claude/modify_settings.json.sh.tmpl` (git_bash arg). git is a manual bootstrap prerequisite installed before `chezmoi init` (winget/PortableGit/scoop) — it can't be a chezmoi-external because chezmoi needs it to run `.sh` scripts.

## `modify_*` Scripts — Extension Dispatch

On Windows, `modify_*` scripts dispatch by file extension:
- `.sh.tmpl` works via `[interpreters.sh]` in chezmoi config
- `.toml` and other non-script extensions do **not** dispatch — use a `run_after_` PowerShell shim instead

Example: codex config is rendered by `dot_codex/modify_config.toml` (Unix) AND `run_after_modify-codex-config.ps1.tmpl` (Windows shim). When editing one, mirror the change in the other. `.chezmoiignore.tmpl` excludes `dot_codex/config.toml` on Windows so the shim is the sole writer there.

## PowerShell `.ps1` Files — UTF-8 BOM Required for Non-ASCII

**`.ps1` files containing non-ASCII MUST start with a UTF-8 BOM (`EF BB BF`).**

Why: PowerShell 5.1's parser falls back to the system ANSI codepage (e.g. cp950 on zh-TW Windows) for files without BOM. UTF-8 multi-byte Chinese sequences mojibake; some decode into PS special tokens (eating closing quotes/parens) which cascade into parser errors on unrelated lines like `[CmdletBinding()]`.

PowerShell 7 handles BOM transparently, so adding it is safe cross-version.

**Critical gotcha:** `00-encoding.ps1`-style runtime setup (`[Console]::OutputEncoding = UTF8`, `chcp 65001`) only affects console I/O — it CANNOT change how the parser decodes a dot-sourced script. The parser reads the file before any setup runs.

**Defense-in-depth:** add BOM to currently-ASCII fragments that might later grow non-ASCII, especially `Documents/_shared-profile.d/*.ps1` (dot-sourced by both PS5 and PS7 profile loaders).

Add BOM to an existing file via Git Bash:
```bash
printf '\xef\xbb\xbf' | cat - file.ps1 > tmp && mv tmp file.ps1
```

Verify:
```bash
head -c 3 file.ps1 | xxd -p   # should print: efbbbf
```

## File Encodings

`.gitattributes` enforces `.ps1` → CRLF (working tree) / LF (git index), **except** under `home/dot_local/bin/`, where a later `home/dot_local/bin/* text eol=lf` rule wins and makes every file there LF. The manual helpers that live there (`switch-pwsh-to-msi.ps1`, `scoop-interactive-update.ps1`) are therefore LF; pwsh 7 reads LF fine.

EOL normalization is independent of BOM (BOM is at byte 0, before any newline) — the two coexist fine. Ship `.ps1` without a BOM anyway; the repo strips them.

## Wrapping a CLI in a pwsh Function

The repo wraps an existing CLI in a shell function, not in a PATH shim. Three pwsh pitfalls:

- `Get-Command <name> -CommandType Application` returns every same-name executable on PATH. Taking `.Source` of a multi-element result joins the paths into one string that cannot run. Add `Select-Object -First 1`.
- Do not collect arguments with `[CmdletBinding()]` and `ValueFromRemainingArguments`. Named binding runs before remaining-argument collection, and common parameters accept prefix matches. The wrapped CLI's short flags then disappear: `-v` binds to `-Verbose`, and `-D <dir>` binds to `-Debug` and leaves `<dir>` orphaned. A bare function reads `$args` and binds nothing.
- `Write-Host` writes to the information stream, so `2>` does not capture it. Write to `[Console]::Error` so the behaviour matches the bash side.

## Windows-Specific Checklist

When changing Windows files, also verify:

1. (`.ps1` with non-ASCII) Does the source start with `EF BB BF`?
2. (`modify_*.toml` or other non-`.sh` Windows config) Is there a matching `run_after_*.ps1.tmpl` shim?
3. (Codex config) Did you mirror the change to both `dot_codex/modify_config.toml` AND `run_after_modify-codex-config.ps1.tmpl`?
4. (New tool) Is the Scoop install command idempotent (e.g. `scoop list <pkg>` guard)?
