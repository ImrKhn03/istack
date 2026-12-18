---
name: make-verify-skill
description: Writes or updates a project's verify-<app> skill that launches the real app, drives it like a user and captures evidence.
argument-hint: "[app or surface] [update]"
disable-model-invocation: true
---

# Make a verify skill

The skill you write is for the next agent, who will read it cold in the middle of a task.

## 1. Learn the app from the repo

Answer from the code; ask the user only what you cannot observe.

- **Surface:** what a user touches (web UI, API, CLI, mobile, desktop). Pick the primary one.
- **Run:** the repo's own dev command, ports, env vars, seed data, auth.
- **Drive:** existing harnesses first (Playwright specs, curl-able endpoints, CLI flags), then a generic recipe: browser for web, HTTP for services, a PTY or tmux session for CLIs.
- **Observe:** screenshots, response bodies, logs, exit codes, database state.
- **Isolate:** whether a second copy can run in parallel without clashing on ports or data. If not, the skill must refuse to drive an instance it did not start.

If the app does not start as checked out, fix that or report exactly why before writing anything.

## 2. Write `.claude/skills/verify-<app>/SKILL.md`

Frontmatter `name: verify-<app>` and a description naming the app, the surface and when to use it. Sections, all from what you found, with no placeholders:

- **Launch:** the exact command, a readiness check that means usable (not merely a process answering), and teardown.
- **Doctor:** one read-only check that the running instance is ours, current and healthy.
- **Drive:** real commands, routes and selectors from this repo; stable handles (labels, data attributes, routes) over coordinates.
- **Evidence:** what to capture and where it is saved. Use the real user path, not test-only endpoints; check side effects (rows, files, messages) as well as what is shown.
- **Cleanup:** stop only what the skill started, by process ID; keep the evidence.

Add `features/README.md` and one file for each of the top 3 to 5 features: what it is, how a user reaches it, how to drive it, the end state that proves it, gotchas.

## 3. Prove it

Execute the new skill once from start to finish: start the app, run the doctor check, exercise one feature, save the evidence, tear down, then confirm the evidence survived the teardown. A skill that was never run is a draft.

## Update mode

When the app changes, compare the feature map with the app's current routes, commands and screens; fix broken steps, add new features, remove dead ones, then prove it again.
