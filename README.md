# istack

A lean development stack for [Claude Code](https://code.claude.com). It has five skills for the loop from idea to merged change and twelve smaller skills for understanding code, measuring, ML work, parallel work and learning from mistakes. One rules file applies to every session on your machine. The skills you type yourself cost almost nothing until used.

It takes the parts of [gstack](https://github.com/garrytan/gstack) and [pstack](https://github.com/cursor/plugins/tree/main/pstack) that change outcomes, rewritten as one consistent set, and leaves out the rest. It is plain Markdown plus two shell scripts. There are no daemons, no build step and no hooks.

## What it fixes

AI coding agents fail in predictable ways. istack answers each one with a gate in a skill or a script that checks it:

| Failure | Answer |
|---|---|
| Calls work done before it has run | `build` compares the full test suite against a clean `main`, builds, and runs the app. Unrun checks are reported as missing, not passed. |
| Fixes the symptom wherever it happens to be looking | `debug` traces the data layer by layer and proves the root cause before anyone edits code. |
| Pads reviews with opinions | `review` reports only findings with a file and line, a trigger, a trace and a way to reproduce. Zero findings is a valid result. |
| Narrates code in comments | A standing rule bans them, and `added-comments.sh` lists every comment line a change adds. |
| Pushes, tags or deploys on its own | `ship` runs only when asked, and irreversible steps need explicit words. |

## Skills

| Skill | Does | Gate |
|---|---|---|
| `/istack:plan` | Checks the premise, traces the current system, lists what could break, picks one design and splits it into checked steps. | No code until you approve. |
| `/istack:build` | Fresh branch from the latest main, failing test first, smallest change, then proof: suite against main, build, lint, real run. | Needs agreed scope. |
| `/istack:debug` | Reproduces, traces, tests hypotheses against data, and reports a causal chain with `path:line`. | Stops after the report until told to fix. |
| `/istack:review` | Proven findings only, ranked blocker, should fix or nit, using [checklists](skills/review/references/checklists.md) for the areas the diff touches. | Never commits or pushes. |
| `/istack:ship` | Changelog and docs, a clean commit, Trivy, push, GitLab MR or GitHub PR, and one wait on the pipeline. | Only when asked. Never pushes to main, force-pushes, tags or deploys without explicit words. |

Claude picks the skill from its description and the routing table in the rules, so you rarely type these commands. They are there when you want to force a step.

### Understanding, measuring and ML

Claude uses these on its own when the request fits.

| Skill | Does |
|---|---|
| `/istack:how` | Explains how part of the codebase works today (entry points, data flow, who owns what), plain definition first, then as deep as you want to go. Read-only. |
| `/istack:why` | Explains why code is the way it is from commits, MR and PR discussions, tickets and changelogs, with citations, keeping what the authors wrote apart from inference. Read-only. |
| `/istack:recall` | Rebuilds where you left off on a topic from past Claude Code sessions, git, MRs and tickets: capsule, threads with status, recurring problems, next move. |
| `/istack:benchmark` | Vets a measured number before anyone acts on it. It names the bottleneck, then checks both sides were tuned, the result is physically possible, nothing errored, the runs repeat, the gain matters end to end, and the work actually ran. Covers model eval scores too. |
| `/istack:ml` | Experiment discipline for training and evaluation: baseline first, splits that do not leak, the metric fixed before training, every run logged, cost checked before cloud GPUs, and metrics for speech, TTS, denoising and LLMs. |

### Commands you type

These run only when you type them.

| Skill | Does |
|---|---|
| `/istack:in-your-own-words` | Restates your goal, the problem behind it, the constraints and what is unclear, before any work starts. |
| `/istack:ketchup` | Catches you up on what changed since your last message and lists every decision waiting on you, with a recommendation. |
| `/istack:reflect` | Turns the session's lessons into fixes at the strongest level: make the mistake impossible, then make it fail a check, then automate it, and only then write it down. Asks before editing. |
| `/istack:no-comments` | Sweeps the comments a change adds: deletes narration and history, rewrites code that needed explaining, turns constraints into tests or types, keeps the rare real "why". |
| `/istack:arena` | Several parallel attempts at a contested design, judged against a rubric, best base picked, best ideas from the rest grafted in. |
| `/istack:swarm` | Parallel workers over slices of a job, or racing on one brief, merged into one report where gaps are never counted as passes. |
| `/istack:figure-it-out` | Plans and runs big or unattended work as small, verifiable experiments, with a decision log you can audit later. |
| `/istack:make-verify-skill` | Writes a `verify-<app>` skill for a project that launches the real app, drives it like a user and captures evidence, then proves it by running it once. |

## Rules

[`rules/istack.md`](rules/istack.md) is under 70 lines and is imported from `~/.claude/CLAUDE.md`, so it applies everywhere. It holds:

- the routing table;
- eleven one-line principles:
  - in your own words;
  - prove it;
  - root cause: subtract first, then make the smallest change;
  - attack the premise;
  - read before writing;
  - checkpoints without blocking on reversible choices;
  - reversible proceeds, irreversible pauses;
  - test behaviour, not implementation;
  - explain the number;
  - build the lever;
  - encode lessons in structure;
- code, git and communication rules, including the comment ban and no AI attribution in commits.

A project's own `CLAUDE.md` adds to these rules and wins on conflict. Put machine-specific routes, such as your own skills, below the import line in `~/.claude/CLAUDE.md`.

## Scripts

[`scripts/added-comments.sh [base]`](scripts/added-comments.sh) lists every comment line the current change adds.

- It compares against the merge base with the default branch, and also covers uncommitted and untracked files.
- It knows the comment syntax of JS/TS, Go, Java, Kotlin, Swift, C-family, Rust, PHP, Python, shell, YAML, Dockerfiles, CSS, HTML, Vue, Svelte and SQL.
- It strips string literals first, so URLs, regexes and `"#fff"` are not flagged.

[`scripts/compare-tests.sh <repo> "<test cmd>" [scratch]`](scripts/compare-tests.sh) runs the suite on your branch and on a detached worktree of the default branch, then prints failures that exist only on each side.

- It never stashes your work.
- It links `node_modules`, `.venv` and submodules into the baseline worktree.
- It reads node:test, jest, mocha, vitest, pytest and go test output.
- Set `BASE_REF` to compare against another branch and `TEST_TIMEOUT_S` to change the time limit (default 600 seconds).

## Install

You need Claude Code 2.1 or later and `git`. The skills also use `rg`, `trivy`, and `glab` or `gh` when they are present.

```bash
gh repo clone ImrKhn03/istack ~/.claude/skills/istack
~/.claude/skills/istack/install.sh
```

Claude Code loads `~/.claude/skills/istack` automatically as the plugin `istack@skills-dir`. The installer adds one import line for the rules to `~/.claude/CLAUDE.md` and is safe to run again. Start a new session to pick it up.

Check the install:

```bash
claude plugin validate ~/.claude/skills/istack
claude plugin details istack@skills-dir
```

To turn it off, run `claude plugin disable istack@skills-dir` and delete the import line from `~/.claude/CLAUDE.md`.

## Credits

- [gstack](https://github.com/garrytan/gstack) by Garry Tan: hard gates per skill, evidence rules for review findings, and "a report is a claim until re-run".
- [pstack](https://github.com/cursor/plugins/tree/main/pstack) by Lauren Tan (MIT):
  - the skills `in-your-own-words`, `how`, `why`, `recall`, `ketchup`, `reflect`, `no-comments`, `arena`, `swarm`, `figure-it-out` (with `show-me-your-work`'s decision log), `benchmark-checklist` and `create-verification-skill`, all rewritten for istack;
  - the explanation style of `teach`, the enforcement ladder of `correct`, and `architect` and `tdd` folded into `plan` and `build`;
  - the principles, in the rules or in the skills where they apply;
  - proven-findings-only review (`interrogate`) and `blast-radius`.
- [Agent Skills](https://agentskills.io) and the [Claude Code skills docs](https://code.claude.com/docs/en/skills): the skill format.

## License

MIT
