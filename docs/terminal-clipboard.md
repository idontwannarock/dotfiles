# Terminal clipboard shortcuts

## Windows and WSL

| Shortcut | Windows Terminal | Ghostex terminal | Rex |
| --- | --- | --- | --- |
| Ctrl+Shift+C | Copy terminal selection | Copy terminal selection | Copy terminal selection |
| Ctrl+Shift+V | Paste clipboard text | Paste clipboard text | Paste clipboard text |
| Ctrl+C | Forward to the inner program | Keep existing interruption behavior | Forward to the inner program (not verified) |
| Ctrl+V | Forward to the CLI image-paste handler | Paste clipboard images as links; otherwise forward the key | Forward to the CLI image-paste handler (not verified) |

Windows Terminal no longer uses Ctrl+C to copy selected text. Use Ctrl+Shift+C.
Ctrl+C reaches the inner program even when Windows Terminal has a selection.
The inner program determines how to handle it.

When Herdr handles mouse selection, hold Shift while dragging to select through
Windows Terminal. Then press Ctrl+Shift+C. Plain mouse selection can copy and
clear immediately; this change does not disable that existing behavior.

Claude Code on WSL already supports Ctrl+V and Alt+V for image paste. Codex CLI
already supports Ctrl+V and Ctrl+Alt+V. No CLI keymap change is required.
Ghostex uses its own image-link integration. Different attachment displays are
expected. A path alone does not prove that the CLI can read the image.

## Deployment

`home/run_onchange_configure-windows-terminal.ps1.tmpl` updates Windows Terminal
on Windows. It explicitly unbinds Ctrl+C/V so built-in defaults do not intercept
them. It merges managed shortcuts and action definitions while retaining
unrelated entries. The script does not configure Ghostex or Herdr.

Rex is configured by hand, not by chezmoi. Its `config.ini` is at
`%LOCALAPPDATA%\Superlogical\Rex\config.ini` and says it will be replaced by
server-side Lua and JSON settings. Set these keys there to match Windows Terminal:

```ini
font_family = CaskaydiaCove Nerd Font Mono
font_size = 13            # pt; Ghostex's 17 is px, the same visual size
copy_on_select = false
[keybinds]
terminal_copy = super+shift+c
terminal_paste = super+shift+v, shift+insert
```

`super` is Ctrl on Windows. Rex reloads `config.ini` without a restart. Add a
chezmoi `modify_` script only after Rex's new settings format is stable.

Orca's terminal is also set by hand, in Settings → Terminal. Chezmoi does not
manage it. Orca keeps the values in
`%APPDATA%\orca\profiles\local-default\profile-state.db`. Match Rex with:

```text
Font family: CaskaydiaCove Nerd Font Mono
Font size:   18
```

Orca's font size is in px and Rex's is in pt. Orca `17` drew cells about 9%
narrower than Rex `13`. Orca `18` matched Rex's line width within 1% in
screenshots. Orca takes whole sizes only
([#49215](https://github.com/stablyai/orca/issues/49215)).

Orca has no fallback font field. Chinese text uses the font that Chromium picks.
Strokes stay thinner than Rex's because the two apps draw text differently.

Before applying on another machine, back up Windows Terminal's `settings.json`.
Test a URL and multiline text without submitting the prompt. Paste a
non-sensitive image and ask the CLI to describe a distinctive marker without
putting the marker in the prompt. Test interruption only on disposable work.
Do not treat an X11 clipboard failure as a keymap failure without checking which
layer received the key.

## Verified behavior

User-operated verification on 2026-10-29 used Windows Terminal 1.25.2733.0,
WSL Herdr 0.9.5, Ghostex 10.39.0, WSL Claude Code 2.1.312, and Codex CLI 0.165.0.

| Path | Text copy/paste | Ctrl+V image recognition | Ctrl+C interruption |
| --- | --- | --- | --- |
| Windows Terminal -> PowerShell | Passed | Not applicable | Passed, with and without selection |
| Windows Terminal -> WSL Herdr -> Claude Code | Passed | Passed | Passed |
| Windows Terminal -> WSL Herdr -> Codex CLI | Passed | Passed | Passed |
| Ghostex -> Claude Code | Passed | Passed | Passed |
| Ghostex -> Codex CLI | Passed | Passed | Passed |

Herdr copy verification used outer Windows Terminal selection with Shift-drag.
No Herdr or Ghostex configuration was changed. Other terminal products and
native Windows CLI binaries are not covered by these results.

## Rollback

Restore the settings backup only if no unrelated settings changed afterward.
Otherwise restore only the four prior shortcut entries. Revert the corresponding
deployment change too, or a later chezmoi apply will restore the new bindings.
No global Windows shortcuts or Linux/macOS terminal settings are changed.
