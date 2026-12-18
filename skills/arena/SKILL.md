---
name: arena
description: Competing parallel attempts at a contested design or artifact, judged against a rubric; the best becomes the base and the rest are grafted in.
argument-hint: "[artifact] [N]"
disable-model-invocation: true
---

# Arena

This costs N full attempts. Use it when the shape matters more than the tokens.

1. **Frame.** Name the artifact. Write a rubric of 3 to 6 concrete, gradeable criteria for this task; candidates do not see it. Choose N (default 3) and vary the candidates where it helps: different models (`opus`, `sonnet`, `fable`) or different stated design directions. Give each its own git worktree or scratchpad folder.
2. **Fan out.** Launch all candidates at once in the background with the same task, pointers to the files that matter, their own output path, and a request for a short rationale listing alternatives they considered and rejected. A candidate that returns nothing is a dropout; carry on with the rest.
3. **Judge.** Launch one fresh read-only judge, on a different model from yours where possible, to score every candidate against the rubric and recommend a base. Meanwhile read every candidate in full and score them yourself, criterion by criterion. If you and the judge disagree, reread both rationales before deciding.
4. **Pick a base:** the candidate a future maintainer can extend most safely. On a tie, the smaller API and cleaner boundaries win.
5. **Graft.** Take the one or two ideas worth having from each other candidate and rework them into the base by hand, so the result is one coherent design. If the candidates converged, ship that shape as is. If they diverged wildly, the task was underspecified: reframe and rerun rather than averaging.
6. **Verify** the result like any other change (`/istack:build`, step 3).

Report the base and why, the judge's verdict, each graft and where it came from, what was rejected, any dropouts, and the verification result.
