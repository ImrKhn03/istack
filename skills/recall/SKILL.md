---
name: recall
description: Rebuilds the user's recent working context on a topic from past Claude Code sessions, git history, merge requests, tickets and docs, then gives a short brief of where things stand and the next move. Use before starting or resuming work, or when the user says "where did I leave off", "recall my work on X", "what have I been working on", "catch me up on X".
argument-hint: "[topic] [time window]"
---

# Recall

Read-only.

1. **Scope.** Pin the topic, the time window (default: the last 7 days) and the project (default: the current one), and say them back. Never read another project's sessions unless asked. If the user already gave you the full state (branch, change, links), skip the search.
2. **Past sessions.** Transcripts are JSONL files in `~/.claude/projects/<slug>/`, where the slug is the project path with `/` replaced by `-`. Sort by modification time, `rg` for the topic, and read only the matching parts. For more than a couple of sessions, give slices to subagents on a cheap model; each returns goal, decisions, open threads, corrections and artifacts (branches, MRs, tickets), citing the session file. Skip the current session.
3. **Shared record.** When the topic names a feature, file, service or bug, also check git history, open and recent MRs or PRs, tickets and docs: what was tried, what was reverted, what users still report. Say which sources you could not reach.
4. **Live state.** Check every branch, MR, PR and ticket you found with `git`, `glab` or `gh`; transcripts go stale.
5. **Brief:**
   - **Capsule:** up to five bullets on what the work is and where it stands.
   - **Threads:** one line each, tagged `[merged]`, `[open MR/PR]`, `[in flight <branch>]`, `[uncommitted]`, `[reverted]` or `[not started]`.
   - **Problems:** up to five recurring ones, including fixes that shipped and were reverted.
   - **Next move:** the one action most worth doing now.
