---
name: debug
description: Finds the proven root cause of a bug, failing test, error, crash, regression or unexpected behaviour, then reports and stops before fixing. Use when something is broken or behaves differently than expected, when tests or builds fail, when the user pastes a stack trace, log or error, or says "why is this happening", "investigate", "debug", "root cause", "it doesn't work".
argument-hint: "[symptom, error or failing command]"
---

# Debug

A plausible story is not a root cause. The output is a causal chain the user can trust.

## 1. Pin it down

- Get the concrete evidence: exact error, failing command, IDs, timestamps, environment. Run the failing command yourself when you can.
- Read current code: `git fetch origin` and compare with `origin/main`. Never reason from a stale checkout.
- Find the smallest reliable reproduction (a failing test, a scratchpad script, a curl). If you cannot reproduce it, say what you tried and work from the evidence.

## 2. Trace and test hypotheses

- Follow the data layer by layer (UI, API, service, queue, store), across repos if needed. Stop at the first layer that produces the wrong value; say which layers behave as designed.
- Write the top two or three hypotheses and the observation that would prove or kill each, then go get it: a log line, a query, a debugger print, a failing assertion. Check the data before believing a theory.
- Shared environments (staging, test, production data) are read-only. Load credentials from env files without printing them. If a read needs permission, ask once.
- Two attempts that do not move you closer: stop, list what is known and unknown, and ask for the missing piece.

## 3. Report, then stop

Verdict in one or two sentences, then:

- **Observed:** the symptom, with IDs.
- **Verified:** what you checked and the values found.
- **Why:** numbered causal chain, each step with a clickable `path:line`.
- **Not verified:** explicit. Label claims measured, inferred or guessed.
- **Proposed fix:** where, why there, what must not change, how it will be proven.

Ask whether to fix it. A question back is discussion; on "fix it", switch to `/istack:build` with the reproduction as the failing test.
