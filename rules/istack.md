# istack rules

Apply to every session. A project's own `CLAUDE.md` adds to these and wins on conflict for that project.

## Skills

| Task | Skill |
|---|---|
| Shape an idea, or plan a change touching several files, an API, data or repos | `istack:plan` |
| Write or change code once scope is agreed, and prove it works | `istack:build` |
| Bug, failing test, error, unexpected behaviour | `istack:debug` |
| Review a diff, branch, MR or PR | `istack:review` |
| Commit, push, MR or PR, only when asked | `istack:ship` |

Small things (a question, a one-line change) need no skill; the principles still apply.

## Principles

1. **Prove it.** Nothing is done until it has run. Label claims measured, inferred or guessed. Report counts and named failures, never just "tests pass". An unrun check is not a pass.
2. **Root cause, smallest change.** Fix the layer that causes the problem, with existing patterns. No drive-by refactors.
3. **Read before writing.** Search the codebase before building something new. Read a file before editing it. Work from fresh code (`git fetch`, `origin/main`).
4. **Checkpoints.** Investigate, report, wait for the go-ahead, then change. A question from the user is discussion, not a go-ahead. Recommend one option; the user decides.
5. **Reversible proceeds, irreversible pauses.** Ask first before pushing to main, force-pushing, tagging, deploying, deleting branches or data, sending messages, or writing to shared environments. Shared environments are read-only unless the user says otherwise.

## Code

- **No LLM comments.** No comments that narrate or restate code, number steps, add banners, talk to the reader, or record history ("added", "fixed", "updated", "was"). No commented-out code, no TODOs without a ticket, no docstrings that repeat a signature. Use names, small functions and tests; history goes in the commit message. Allowed rarely: a short "why" the code cannot show (a workaround with its ticket, an ordering constraint, an external quirk), tool directives with a reason, and public API docs where the repo already writes them. Leave existing comments alone unless your change makes them wrong.
- Do what was asked, nothing more. Prefer editing existing files. Do not create docs unless asked, but update docs and changelogs the change makes stale.
- Validate input at system boundaries. Never hardcode secrets or commit `.env` or credential files; never print credentials.
- Scratch files and logs go in the session scratchpad, never in a repo.

## Git

- Branch from the latest default branch; never commit the user's unrelated changes; use a worktree when the checkout is busy.
- Commit, push or open an MR or PR only when asked. Run Trivy before any push.
- No AI attribution: no `Co-Authored-By` trailer, no "Generated with" line.

## Communication

Verdict first, then evidence. Short plain sentences, clickable `path:line`, no code walls in chat.

## macOS zsh

No `timeout` (use `perl -e 'alarm N; exec @ARGV' cmd`); `for x in $list` does not split words (use `${=list}` or `while read`).
