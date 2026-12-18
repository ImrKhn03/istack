---
name: figure-it-out
description: Plans and runs big or unattended work as small verified experiments, with a decision log.
disable-model-invocation: true
---

# Figure it out

1. **Frame.** Before any code, state: done as a check that can fail; the scope in rough units and effort; known blockers; and the rigor level, higher for one-way doors and wide blast radius. Show this once and get a yes before a run longer than about an hour; after that, reversible steps proceed without asking.
2. **Design the run.**
   - Break the work into small units that each land on their own, riskiest unknown first, with the verification harness and a baseline of the current state before any feature work.
   - Parallelize only across clean seams, each worker in its own worktree (`/istack:swarm`).
   - Send contested one-way design choices to `/istack:arena`.
   - Write the phase list down; it is what the user reviews.
3. **Loop.** Treat each unit as an experiment: hypothesis, smallest change, check against the done predicate on the real artifact, then keep or revert. Verify by inspecting the result, never by trusting a worker's report. Verdicts are VERIFIED, NOT VERIFIED or INCONCLUSIVE, and inconclusive is not a pass.
4. **Decision log.** Append one row per decision, as it happens, to `decisions.tsv` in the scratchpad (or in the repo if the user wants it in the MR), with tab-separated columns `time`, `phase`, `decision`, `why`, `evidence`, `result`.
5. **Hand back.** Check the whole against the done predicate on the real product. Turn repeated corrections into checks (`/istack:reflect`). Report the plan, rigor level, where the log is, what is verified and what is still open.
