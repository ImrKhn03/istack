---
name: why
description: Explains why code works the way it does from the written record - commits, MR and PR discussions, tickets, changelogs and docs - with citations, keeping what the authors wrote apart from inference. Use for "why does X work this way", "why did we pick Y", "when did this change", regressions, postmortems, and unexplained constants or thresholds. Read-only. For how it works, use istack:how.
argument-hint: "[code, decision or behaviour]"
---

# Why

Answer from the record, not from reading the code and guessing.

1. Find where the target came from: `git log -L <start>,<end>:<file>` or `git log -S '<symbol>' --format='%h %ad %an %s' --date=short`, then `git show` each commit that introduced or changed it. `git blame -w -C` for single lines.
2. Follow each commit to its MR or PR and ticket (keys in the message, `glab mr list --search <text>`, `gh pr list --search <sha>`) and read the description and the review discussion. Read the changelog and docs entries from the same time.
3. If the trail is thin, widen: neighbouring commits by the same author, related tickets, design docs.
4. Report:
   - **Answer:** one or two sentences.
   - **Evidence:** what the authors wrote, quoted briefly, with commit, MR or PR, ticket and date.
   - **Inferred:** your own reading, marked as inference.
   - **Unknown:** what the record does not answer.

Never present inference as the authors' intent.
