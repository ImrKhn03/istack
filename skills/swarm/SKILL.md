---
name: swarm
description: Fans out parallel workers over slices of a job, or races them on one brief, and merges the results into one report.
argument-hint: "[job] [N]"
disable-model-invocation: true
---

# Swarm

1. **Frame.** Write what done means and the report the swarm must return. Choose the shape: split into slices (every slice must be covered), race N workers on one brief (decide the winner rule first: first to pass, rank all, or best of), or a mix.
2. **Brief.** Each brief stands alone: goal, scope, its exact slice, how to verify, and the report format, which is `PASS`, `ISSUES` listing every issue it can prove, or `BLOCKED` with the reason. Workers that write get their own worktree or output folder. Workers that measure get the exact commits and method.
3. **Fan out** every worker in one message, in the background. Mechanical slices can run on a cheaper model (`sonnet` or `haiku`).
4. **Aggregate.** Read each result. One that lacks what its brief required gets one rerun; after that it is a gap, and a gap is not a pass. Do not paste raw worker output.
5. **Report** one table (slice or arm, result, evidence), the issues as one-liners, gaps and dropouts, and the winner rule if it was a race.
