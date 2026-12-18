---
name: review
description: Reviews a code change and reports only proven findings - each with file and line, the triggering input, the trace and a way to reproduce. Use before merging or shipping, after finishing a change, or when the user says "review", "check my changes", "review this MR/PR/branch", "anything wrong with this". Never commits or pushes; fixes only when asked.
argument-hint: "[branch | MR/PR | path] [fix]"
---

# Review

## 1. Pin the target

Say in one line what is under review: by default this branch against its merge base (`git diff $(git merge-base HEAD origin/main)`) plus uncommitted changes; or an MR/PR (`glab mr diff <id>`, `gh pr diff <id>`) with its description; or paths the user named. Ask once if ambiguous.

## 2. Read for real

- The whole diff, then each changed function's callers, its tests, and the paths it now affects.
- Scope drift: what is in the diff that was not asked for, and what was asked for that is missing.
- `bash ${CLAUDE_PLUGIN_ROOT}/scripts/added-comments.sh [base]`: every added narrating, history or commented-out-code comment is a finding.
- Work through `references/checklists.md` for the areas the diff touches.

## 3. Prove each finding

A finding needs: `path:line` with the quoted code, the trigger (a concrete input or state), the trace, the consequence, and proof (a command or test that shows it; otherwise label it **inferred** and say why). One root cause is one finding. Zero findings is a valid result; no padding with style preferences.

Severity: **blocker** (data loss, security hole, production break, failing or missing tests for changed behaviour), **should fix** (real bug on a rarer path, broken contract, misleading doc), **nit** (only if asked).

## 4. Report

```
Verdict: ship | fix first | needs discussion   (one line why)
Target:  <what was reviewed>

| # | Severity | Where | Finding | Proof |

Not checked: <areas skipped and why>
```

Fix only when asked (`fix`, or "fix them"): blockers first, each with a test, then re-prove with `/istack:build` step 3. Never commit, push or approve in this skill. For a large or risky diff, offer a second pass by fresh subagents given the diff and file pointers, not your conclusions.
