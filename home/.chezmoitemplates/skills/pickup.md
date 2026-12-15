## Purpose

Boot a new session from a previously saved handoff file. Reads the file, invokes any suggested skills, then proceeds with the next steps -- no summarizing, no confirmation.

## Resolve the handoff file

Compute the **repo slug** from the current working repo: take `dirname(realpath(git rev-parse --path-format=absolute --git-common-dir))` (falling back to `$PWD` if that fails) and replace every `:`, `\`, `/`, and `.` with `-`. Example: `D:\ws\github\dotfiles` becomes `D--ws-github-dotfiles`.

Use `git-common-dir`, **not** `git rev-parse --show-toplevel` -- inside a linked worktree the latter returns that worktree's path, which would make handoffs written from a sibling worktree unreachable. `--path-format=absolute` goes **before** `--git-common-dir`: the flag affects only the options that follow it, so placed last it silently does nothing and still exits 0. `handoff` derives its slug the same way; the two must agree.

Then look in `~/.agent/handoffs/<repo-slug>/`. Resolution order, given the user's argument:

1. **Exact ID** (with or without `.md`): `<id>.md` -- single file match.
2. **Slug only** (e.g. `phone-ssh-shortcuts`): glob `*__<slug>.md`. If exactly one match, use it. If multiple, list them with mtime and ask the user which.
3. **Date prefix** (e.g. `2026-05-26` or `2026-05-26-1430`): glob `<prefix>*.md`. Same disambiguation rule as slug.
4. **No argument**: pick the file with the latest mtime.

If nothing matches in `~/.agent/handoffs/<repo-slug>/`, check the legacy locations once, in order: `~/.local/state/handoffs/<repo-slug>/` (the pre-`~/.agent` location), then `<repo>/.claude/handoffs/` (files written before 2026-05-26). If still nothing, sweep every slug directory once: glob `~/.agent/handoffs/*/` for the same pattern. Cross-repo handoffs written before their resume line carried a `cd` are what this catches -- they get invoked from the repo they were written *from* rather than the one they are *for*, and the exact-match rules above have no way to reach them. A hit here is not an ordinary resolution: before reading the file, say which repo it belongs to and that the rest of this session works on that repo's behalf. If the sweep is empty too, report the absolute paths searched and stop -- do not invent a file.

## Read the kind

The file may open with YAML frontmatter carrying `handoff_kind`. Note which kind it is before doing anything else -- it decides how this file leaves the todo list at the end.

- **`succession`** -- one round of a continuing line of work. `handoff` archives its predecessor when it writes the successor, so this file is already the only open one on that line. When you hand off again, `Close out` does not apply: step 4b of `handoff` retires this file.
- **`task`** -- a distinct piece of outstanding work. `Close out` below applies in full.
- **No frontmatter, or no `handoff_kind`** -- read it as `task`. Every handoff written before this convention is in that state, and `task` is the reading that never archives anything without the user present.

Do not re-derive the kind from the filename, the slug, or how many same-slug files sit beside it. An unlabelled file is `task`, however continuous the line looks.

## Apply

1. Read the resolved file in full.
2. Invoke each skill listed under `## Suggested skills` (use the Skill tool / equivalent on Codex). If a listed skill is not available, note it briefly and continue.
3. If the args end with `in <language>` (the suffix `handoff` puts on the resume line), conduct this session in that language and drop it from the args -- it is a directive to you, not a refinement of the work.
4. Proceed with the items under `## Next steps`. Treat any remaining user-supplied args (beyond the ID) as additional context that supersedes or refines the first next-step item.
5. Do not summarize the handoff content back to the user. Do not ask for confirmation. Just continue working.

**When the file has no `## Next steps`.** `handoff` guarantees the section, but nothing stops a session from writing a file into `~/.agent/handoffs/` by hand, and report-shaped ones routinely skip it. Steps 2 and 4 above and the whole of `Close out` then have nothing to bind to. Do not invent a list, and do not proceed silently: **name the section you are treating as next steps in your first message** -- "this file has no `## Next steps`; I am taking the open questions in the last section as the list" -- so the user can overrule the choice before any work happens. If no section can stand in, stop and ask rather than starting. A missing `## Suggested skills` reads the same way: invoke nothing, and say so.

## Close out

**This section applies to `task` handoffs only.** A `succession` leaves the todo list through `handoff` step 4b when the next round is written -- unconditionally, no question, because the session writing the successor declared the supersession. Running `Close out` on one as well would ask the user to approve a move that already happened.

That does not make a `succession` unfinishable. When the line of work genuinely ends -- the last round meets its criteria and there is no next round -- run `Close out` on it exactly as written. The distinction is *ends* versus *continues*, not the kind.

`~/.agent/handoffs/<repo-slug>/` doubles as a todo list, so a finished handoff has to leave it. Apart from a handoff with no nameable next steps, this is the only step in `pickup` that asks the user anything.

A pickup often changes direction midway, so some items stop applying without ever being met. Each item under `## Next steps` is in exactly one of three states:

- **Met** -- its success criterion holds and you can point at evidence.
- **Dropped** -- the user said it no longer applies. This is the user's call, never yours. It counts only when the user said so in this session, or names the item when answering the question in step 3. A new plan that looks like it replaces the item, topic drift, and your own reading that it became moot do not count. Record the user's reason in their words.
- **Outstanding** -- anything else.

**If the direction visibly changed and items are still outstanding**, ask once which of them still apply, naming them. This is a question about the items, not an archive offer; say nothing about archiving yet. The answer settles the items, and step 1 follows only if none is left outstanding.

Once **every** item is met or dropped:

1. List every item with its state: for a met item the evidence -- the merged PR, the passing command and its output, the file that now exists, never recollection; for a dropped item the user's stated reason. A handoff whose items are all dropped is still archivable.
2. Move out whatever has to outlive the lookup. Archiving discards nothing, but only while something still points back:
   - **Route each thing to its home, then cite it.** Decisions (why this path, what was deliberately not done) go to `{{ .n.memoryDir }}/<repo-slug>/`; recurring principles go to the project's `context/` or, if they hold for every project, to the dotfiles repo's `home/dot_agent/reference/`; non-public, site-specific conventions go to `~/.agent/local/`, deployed by a private workspace. The four homes and the axes that pick between them are in `handoff`'s Principles. Do this **before** the `mv` -- a ruling left in the handoff vanishes from every lookup the moment the file moves. A direction change is itself a ruling: what changed and why goes to memory, or the archived file becomes the only trace of why the dropped items were dropped.
   - **Do not carry material forward in the successor instead.** That defers the loss by one round rather than preventing it, and a `succession` is archived every round with nobody watching.
   - **Durable reference material gets cited by its post-archive path.** Half a finished handoff is spent todos; the other half can be an inventory, a dependency map, a batch plan that the next several sessions still need. Have a living artifact -- a memory file, the project's `docs/` -- name it as `~/.agent/handoffs/<repo-slug>/archive/<ID>.md`, the path it will hold **after** the move, never the one it holds now. A citation written against the current path breaks in the same step that creates it.
3. Ask whether to archive this handoff -- unless the user has a standing instruction to archive without asking (a per-repo memory, or something they said earlier in this session). The question names every item you propose to treat as dropped, so the user can refuse any of them. A standing instruction replaces the question, never the evidence in step 1, and it never makes an item dropped.
4. If the user agrees, `mv` the file to `~/.agent/handoffs/<repo-slug>/archive/<ID>.md`, creating the directory if missing. `<repo-slug>` is the directory the file was **resolved from** -- the repo the handoff is for -- which is not the current repo's slug when the cross-repo sweep found it. Archiving into the cwd's tree would lose the file from the only directory anyone will look in. The resolved directory is also the destination when the file came from one of the legacy locations -- archiving doubles as the migration out of them.

Hard rules:

- **Never `rm` a handoff.** Archiving is a move. In 2026-08-03 a session judged five handoffs "done" by how similar their slugs looked to finished work and deleted them; two had never been started. `~/.agent/handoffs/` is not under version control, so a wrong call there is unrecoverable, while a wrongly archived file costs one `mv` to bring back.
- **Never decide "done" yourself.** Unmet or unverifiable criteria mean not done. If you cannot point at evidence for an item, say so and leave the file where it is. The same holds for "dropped": you may propose it in a question, you may not assume it.
- **Never move a handoff the user did not agree to move** -- including ones you noticed in the same directory while working. A standing instruction is agreement, and it covers only the handoff you just finished; it never reaches the neighbours. `handoff` step 4b is the one exception, and a narrow one: it moves exactly the file named in the new handoff's `supersedes` key, and nothing else.
- **Never archive a `succession` from `pickup` because the round went well.** A round ending is not the line ending. The successor's `supersedes` retires this file; if you archive it here too, the `mv` fails or the file is gone before the successor names it.
- **Say nothing about archiving while any item is outstanding.** A partially finished handoff is still live. An item is outstanding until it is met or the user has dropped it.

The archive lives in a subdirectory on purpose: resolution above only globs `<repo-slug>/*.md`, so archived files drop out of every lookup with no change to the matching logic. That is also why step 2 exists -- dropping out of every lookup is exactly what makes an unmoved decision unfindable.

This step belongs to `handoff`/`pickup` alone. It is deliberately not wired into `finish-branch`: plenty of handoffs -- cross-repo cleanups, `code:review-architecture` reports -- correspond to no branch at all, and tying the two lifecycles together would leave those permanently unarchivable.

## Anti-patterns

- **Don't** print the entire handoff file back to the user -- they wrote it; they know what's in it.
- **Don't** re-fetch references unless a next-step requires them. The handoff lists references so future-you knows they exist, not so you load them eagerly.
- **Don't** skip the suggested skills -- they were chosen at handoff time precisely because the next steps need them.
