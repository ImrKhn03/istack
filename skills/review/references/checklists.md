# Review checklists

Use only the sections the change touches. Each line is a question; a "no" with proof is a finding.

## Correctness

- Empty, null, first, last, single and very large inputs handled?
- Error paths: is every failure caught at the right level, logged once, and surfaced correctly? No swallowed errors.
- Async: awaited promises, no unhandled rejections, no races between concurrent calls, retries idempotent, timeouts set.
- State: reconnects, interrupts and cancellations leave state consistent; listeners and timers are cleaned up.
- Off-by-one, time zones, units (ms versus s), encoding, locale.

## Data

- Old records without the new field still work? Migrations reversible or safe to run twice?
- Every reader of a changed field, event or schema updated (search all repos)?
- Indexes for new queries; no unbounded queries or full scans on hot paths.

## Security

- Untrusted input validated at the boundary (type, length, format); output encoded for its context (HTML, SQL, shell, URL).
- No string-built SQL, shell commands or file paths from user input; paths normalised against traversal.
- Authentication and authorisation checked on every new route or action, server side.
- No secrets in code, logs, URLs or error messages; no personal data logged.
- New dependencies: maintained, pinned, no known HIGH or CRITICAL vulnerabilities (Trivy).

## Performance

- No N+1 calls or queries in loops; batched where possible.
- No synchronous I/O or heavy CPU on request hot paths.
- Bounded memory: streams for large payloads, caches with limits and expiry.
- Frontend: no needless re-renders, large bundles or layout shifts introduced.

## API and contracts

- Backward compatible, or versioned with every consumer updated in the right deploy order?
- New optional parameters default to the old behaviour.
- Errors return consistent status codes and shapes.
- Config keys and env vars documented where the repo documents them.

## Frontend

- Reuses existing components and styles; strings in every locale file.
- Keyboard reachable, labelled controls, visible focus, sufficient contrast.
- Loading, empty and error states exist.

## Design and readability

- Can a new reader find where a value comes from and what can change it in under a minute? Wrappers and adapters that only forward to one implementation should be inlined.
- State kept as narrow as possible: returns over mutation, locals over fields, derived values over synced copies.
- Types make invalid states impossible (unions or enums rather than flag combinations); input parsed once at the boundary, not re-validated inside.
- Each piece of state has one owner and each task one way to do it; old paths removed rather than kept beside the new one.
- Operations that change state converge if run twice or after a crash halfway.

## Tests

- Would the new tests fail without the change? Do they test behaviour, not implementation? Expected values come from the requirement, not from the code under test.
- Edge cases from the plan covered.
- Same failures as main, plus the new passing tests (see `/istack:build` step 3).

## Docs and comments

- Changelog and docs updated where the repo keeps them.
- No narrating, history or commented-out-code comments added (`scripts/added-comments.sh` in the plugin root).
