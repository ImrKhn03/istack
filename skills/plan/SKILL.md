---
name: plan
description: Shapes an idea or a non-trivial change before any code is written - checks the premise, traces how the system works today, lists what could break, picks one design and splits the work into small checked steps for approval. Use for vague ideas ("should we build X", "help me think this through"), and before changes that touch several files, an API, schema, data, config or more than one repo, or when the user says "plan", "design", "approach", "how would we". Writes no code until approved.
argument-hint: "[idea or change]"
---

# Plan

Hard gate: no source edits until the user approves. Reading, running read-only commands and writing the plan file are fine.

## 1. Check the premise

- Restate the goal in two sentences: who it is for and what changes for them. Ask the user to correct it if unsure.
- Search before building: the codebase, its docs, existing libraries and tools. "This already exists in X" is a valid outcome.
- For a vague idea, ask only what the search did not answer, one question at a time, with your recommended answer: who uses it, the smallest version that proves it, how we will know it worked (a number and a date), what must not break.
- If the ask looks like the wrong problem, say so in one line; the user decides.
- Before an unfamiliar area, use `istack:how` for how it works and `istack:why` for why it is that way.

## 2. Understand what exists

- `git fetch origin` and read the current default branch; never plan from stale code.
- Trace the path the change touches, end to end, across repos if needed, with `path:line`.
- Find every caller and consumer of what will change (`rg` the function, event, field, env var, route).

## 3. Blast radius

- What could break: each consumer, old data versus new data, other clients sharing the code, deploy order between services.
- Edge cases: empty, first, defaults, concurrency and retries, reconnects, timeouts, large inputs, permissions.
- Anything that changes state: what happens if it runs twice, or crashes halfway? Design it to converge from whatever state it finds.
- The one fact that makes the change safe, and the test or query that will prove it.

## 4. Decide and split

- Sketch the shape before code: types, function signatures, module boundaries. Compare two shapes. Prefer the one with a single owner for every piece of state, a single supported path for every task, and the narrowest interface for callers. For a novel or contested design, run `/istack:arena`.
- Model the domain: explicit states and transitions instead of combinations of boolean flags. If a new requirement only fits with a workaround, redesign the part it touches rather than bolting it on.
- Foundations first: data model and core types, then scaffolding and the way to verify, then features.
- Concurrency: if several actors write the same file, key, record or branch, remove the sharing before adding locks.
- Migrations: aim at the target design. When nothing external depends on the old API, move every caller and delete the old one in the same change instead of keeping a compatibility layer.
- Product trade-offs: the better user experience beats implementation convenience; fewer polished features beat many rough ones.
- One recommended design, at most one alternative, each with its trade-off in a sentence. Smallest change in the layer that causes the problem; reuse existing patterns; justify any new dependency, config key or file.
- Steps, each small, keeping the build green, with its check:

```
1. <step>  - files: a.ts, b.ts  - done when: <command and expected result>
```

## 5. Approval

Short plans go in chat. Longer ones go in a file the user can annotate (with `plannotator-annotate` if installed): the repo's existing plans folder if it has one, else the session scratchpad. Then stop. A question back is discussion; only an explicit go-ahead starts `/istack:build`.
