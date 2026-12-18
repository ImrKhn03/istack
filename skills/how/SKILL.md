---
name: how
description: Explains how a part of the codebase works today - architecture, runtime flow, where things live and which layer owns what - so an engineer new to the area can work in it with confidence. Use for "how does X work", "walk me through", "where should this live", "which module owns this", "teach me", or before changing code nobody has read yet. Read-only. For why it was built that way, use istack:why.
argument-hint: "[subsystem, flow or question]"
---

# How

Read-only: nothing changes.

1. If the scope is unclear, state your interpretation in one line and go; the user can redirect.
2. Explore in a subagent (Explore or general-purpose) so bulk reading stays out of the main conversation. Give it the question and this brief: write the explanation a senior engineer new to this area needs to work in it with confidence: entry points, the path data takes, who owns which state, where the boundaries are, and anything surprising, each with `path:line`.
3. Present its findings, lightly edited:
   - Open with a plain definition: what kind of thing this is, using the standard industry term where one exists, then what it does in this codebase.
   - Give the smallest complete answer first, two or three sentences, and stop. Then the flow step by step, then edge cases, as far as the user wants to go.
   - Explain mechanisms, not metaphors. Listing functions is reference, not explanation; say what problem each part solves and how.
   - For three or more moving parts, draw a short series of small diagrams, each adding one part, instead of one diagram with everything.
   - No framing labels ("key insight", "TL;DR"), no walls of text.
4. End with the threads worth following next, and suggest `istack:why` when the reason behind a design is unclear.
