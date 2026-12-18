---
name: build
description: Implements an agreed code change and proves it works - fresh branch from the latest main, failing test first, smallest change in the right layer, no narrating comments, then tests compared against a clean main baseline, build, lint and a real run. Use whenever writing or changing code once scope is agreed, or when the user says "implement", "build it", "fix it", "go ahead", "does it work", "run the tests", "verify".
argument-hint: "[what to build]"
---

# Build

Scope must be agreed: an approved plan, a clear small request, or an explicit go-ahead. Non-trivial and unplanned means `/istack:plan` first.

## 1. Fresh base

- `git fetch origin` and branch from the default branch: `git checkout -b <type>/<ticket>-<slug> origin/main`. If the user is already on a branch for this work, stay on it.
- Never carry the user's uncommitted changes. If the checkout is busy, use a worktree in the scratchpad: `git worktree add <scratchpad>/<repo>-<slug> -b <branch> origin/main`.

## 2. Change

- Read the code you will change and its neighbours; follow the repo's patterns, helpers and error handling.
- Behaviour change with tests in the repo: write a test named for the behaviour, see it fail for the right reason, then make it pass. For a bug, the test reproduces it. No test beats a bad one: if a test would mostly exercise mocks, need heavy infrastructure, or depend on timing, use the closest executable check (a script, a curl, a browser run) and say so.
- Let the types carry the rules: unions and enums over boolean flags, parse input into domain types once at the boundary, make invalid states impossible to construct.
- Smallest change in the layer that causes the problem. No drive-by refactors or reformatting; note them instead. New optional parameters default to the old behaviour.
- No narrating, step-numbered, history or commented-out-code comments (see the rules). Before finishing, run `bash ${CLAUDE_PLUGIN_ROOT}/scripts/added-comments.sh` and remove what it lists that is not an allowed "why" or tool directive.
- Work in slices; after each, run the nearest tests. Two unexplained failures in a row: stop and switch to `/istack:debug`.

## 3. Prove

1. **Full suite against main.** Many repos have failures that already exist on main; what matters is "same failures as main, plus N new passing tests". Never get a baseline by stashing.

   ```bash
   bash ${CLAUDE_PLUGIN_ROOT}/scripts/compare-tests.sh <repo-dir> "<test command>" <scratchpad-dir>
   ```

   It builds a detached worktree of the default branch (or `BASE_REF`), links `node_modules`, `.venv` and submodules, runs both with a time limit (`TEST_TIMEOUT_S`, default 600) and prints the failures unique to each side. It reads node:test, jest, mocha, vitest, pytest and go test output.
2. **Build, types, lint** as CI runs them (read `.gitlab-ci.yml`, `.github/workflows/*` or the package scripts).
3. **Real run** when the change is visible: click through a UI flow in a browser, curl an API with a good and a bad input, run a CLI with real arguments. If the repo has a `verify-<app>` skill, use it; if driving the app is hard and no such skill exists, suggest `/istack:make-verify-skill`.

Tests that need a database or service: start a throwaway instance in the scratchpad, export its URL, stop it afterwards.

## 4. Report

What changed and why (files), edge cases covered, any behaviour change that remains, and the proof: `branch X passed / Y failed; main X / Y; new failures: none | <names>`, build and lint results, what the real run showed. List every check not run and why; an unrun check is not a pass. Do not commit unless asked; that is `/istack:ship`.
