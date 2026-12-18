---
name: no-comments
description: Removes LLM-style comments from a change - narration, step numbers, history notes, commented-out code - keeping only the rare comment that says something the code cannot. Use for /istack:no-comments.
argument-hint: "[base-ref]"
disable-model-invocation: true
---

# No comments

1. List the comments the change adds: `bash ${CLAUDE_PLUGIN_ROOT}/scripts/added-comments.sh [base-ref]`.
2. Judge each one:
   - **Delete:** it narrates or restates the code, numbers steps, is a banner, talks to the reader, records history ("added", "fixed", "now uses", "was"), is commented-out code, a TODO without a ticket, or a docstring that repeats the signature.
   - **Fix the code instead:** it explains code that is confusing. Rename, extract or simplify until the comment is unnecessary, then delete it.
   - **Encode instead:** it states a constraint ("do not remove", "must run before X"). Offer a test, type or assertion that enforces it; once approved, add it and delete the comment.
   - **Keep:** a short reason the code cannot show about something we cannot change (an external API quirk, a workaround with its ticket), a tool directive with its reason, or public API docs where the repo already writes them.
3. Apply the deletions and code fixes. Touch only comments the change added.
4. Rerun the script and the nearest tests. Report how many were deleted, each one kept with its reason, and constraints encoded or left open.
