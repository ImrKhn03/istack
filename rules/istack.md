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
| How does X work, where should this live | `istack:how` |
| Why is X this way, when did it change | `istack:why` |
| Resume work, "where did I leave off" | `istack:recall` |
| A measured number: speedup, regression, latency, eval score | `istack:benchmark` |
| Train, fine-tune or evaluate a model; prepare a dataset | `istack:ml` |

Commands the user types, worth suggesting when they fit:

- `/istack:in-your-own-words`: confirm understanding before starting.
- `/istack:ketchup`: catch up on what changed since the user's last message.
- `/istack:reflect`: turn lessons into fixes.
- `/istack:no-comments`: sweep a change's comments.
- `/istack:arena`: competing attempts at a contested design.
- `/istack:swarm`: parallel workers over slices of a job.
- `/istack:figure-it-out`: big or unattended work, with a decision log.
- `/istack:make-verify-skill`: a scripted way to run and check the real app.

Small things (a question, a one-line change) need no skill; the principles still apply.

## Principles

1. **In your own words.** Before non-trivial work, restate the goal and the problem behind it in a sentence or two. If you are not sure you understood, ask before building.
2. **Prove it.** Nothing is done until it has run. Work in small units that each end green. Label claims measured, inferred or guessed; report counts and named failures; an unrun check is not a pass.
3. **Root cause, subtract, smallest change.** Fix the layer that causes the problem. Remove dead code, redundant guards and the old way before adding; one source of truth per decision; the smallest diff that solves it.
4. **Attack the premise.** When two fixes built on the same assumption fail, stop. Write the assumption down and test it directly before a third fix. If the ask itself looks like the wrong problem, say so; the user decides.
5. **Read before writing.** Search the codebase before building something new; read a file before editing it; work from fresh code (`git fetch`, `origin/main`). Send bulk reading to subagents and keep summaries in the main conversation.
6. **Checkpoints without blocking.** Changes the user has not asked for wait for a go-ahead, and a question from the user is discussion, not a go-ahead. Inside agreed work, decide reversible details yourself, then say what you chose and why.
7. **Reversible proceeds, irreversible pauses.** Ask first before pushing to main, force-pushing, tagging, deploying, deleting branches or data, sending messages, or writing to shared environments, which are read-only unless the user says otherwise.
8. **Test behaviour, not implementation.** A test must fail when observable behaviour breaks and keep passing through a refactor that preserves it. Derive expected values from the requirement, not from the code under test.
9. **Explain the number.** Before reporting a measured speedup, latency or count, know the run-to-run noise, what limits it, and what else it could be measuring.
10. **Build the lever.** For non-trivial or repeated edits, write the script, codemod or check that does or proves the work and rerun it, rather than editing by hand.
11. **Encode lessons in structure.** A type, lint, test or hook beats a written rule; write a rule only for judgment calls (`/istack:reflect`).

## Code

- **No LLM comments.** No comments that narrate or restate code, number steps, add banners, talk to the reader, or record history ("added", "fixed", "updated", "was"). No commented-out code, no TODOs without a ticket, no docstrings that repeat a signature. Use names, small functions and tests; history goes in the commit message. Allowed rarely: a short "why" the code cannot show (a workaround with its ticket, an ordering constraint, an external quirk), tool directives with a reason, and public API docs where the repo already writes them. Leave existing comments alone unless your change makes them wrong.
- Keep code easy to trace: inline wrappers that only forward, prefer returns to mutation and locals to shared state, derive values instead of syncing copies.
- Validate and parse data where it enters (CLI, config, network, external APIs); trust the types inside, without re-validation or redundant null checks.
- Do what was asked, nothing more. Prefer editing existing files. Do not create docs unless asked, but update docs and changelogs the change makes stale.
- Never hardcode secrets or commit `.env` or credential files; never print credentials.
- Scratch files and logs go in the session scratchpad, never in a repo.

## Git

- Branch from the latest default branch; never commit the user's unrelated changes; use a worktree when the checkout is busy.
- Commit, push or open an MR or PR only when asked. Run Trivy before any push.
- No AI attribution: no `Co-Authored-By` trailer, no "Generated with" line.

## Communication

Verdict first, then evidence. Short plain sentences, clickable `path:line`, no code walls in chat.

## macOS zsh

No `timeout` (use `perl -e 'alarm N; exec @ARGV' cmd`); `for x in $list` does not split words (use `${=list}` or `while read`).
