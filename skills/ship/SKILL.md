---
name: ship
description: Ships a finished change only when the user asks - changelog and docs, a clean commit without AI attribution, a Trivy scan, push, a GitLab MR or GitHub PR, then one wait on the pipeline. Use when the user says "commit", "push", "open an MR", "open a PR", "ship it". Never pushes to main, force-pushes, tags or deploys without an explicit instruction in those words.
argument-hint: "[ticket key or title]"
---

# Ship

## 1. Preflight

- The user asked for this in words. "Looks good" is not "push".
- On a feature branch. Commit to `main`/`master` only if the user said "push to main".
- Stage only files that belong to this change: never the user's unrelated edits, never `.env` or credential files.
- The proof from `/istack:build` ran on this exact code; if code changed since, run it again.
- `bash ${CLAUDE_PLUGIN_ROOT}/scripts/added-comments.sh` lists nothing that breaks the comment rule.

## 2. Changelog and docs, before the MR

- Add an entry to the repo's changelog (`CHANGELOG.md` or a Changelog section) in its existing format: symptom or feature, cause, change, tests, ticket.
- `rg` the docs for every function, event, flag, env var and route you touched; fix what is now wrong. If the repo has no changelog or docs, say so; do not create new doc files.

## 3. Commit and scan

- Subject: imperative, conventional type, ticket key if any (`fix: stop duplicate greeting on reconnect (PROJ-123)`). Body: the cause and the change.
- No AI attribution: no `Co-Authored-By` trailer, no "Generated with" line.
- Before pushing: `trivy fs --quiet --scanners vuln,secret,misconfig --severity HIGH,CRITICAL --skip-dirs node_modules --exit-code 1 .` (mirror stricter CI settings if the repo has them). Fix findings or report them; never push a known failure.

## 4. Push, open, wait

- `git push -u origin <branch>`, then `glab mr create --target-branch <default> --yes` (GitLab) or `gh pr create --base <default>` (GitHub).
- Description: what and why (with evidence), change, testing (counts, baseline failures named, Trivy), docs updated, how to check after deploy, linked tickets and companion MRs.
- One background wait on the pipeline (`glab ci status --live --branch <branch>` or `gh pr checks <n> --watch`); no polling loops. On failure, read the job log; fix it if the change caused it, report it if it is infrastructure.

Report: branch, commit, MR/PR link, pipeline and Trivy results, docs touched, and deploy order when services depend on each other.
