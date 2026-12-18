---
name: ketchup
description: Summarises what happened since the user's last message and the decisions now waiting on them.
disable-model-invocation: true
---

# Ketchup

Read-only: change nothing, start nothing, post nothing.

1. Gather everything since the user's last message: your own work, reports from subagents and other sessions, and the current state of every branch, MR or PR, pipeline and agent this conversation touched. Check each number against its source before showing it.
2. Reply in this order:
   - **One sentence** naming what is waiting on the user, or saying nothing is.
   - **What happened**, under 100 words: one plain bullet per request, giving its outcome and its status (done, running, failed, not checked). Describe what changed for them, not how you did it. Leave out hashes, paths and commands unless they need one to act. Name any bug found on the way.
   - **Waiting on you**: each decision only the user can make (a product choice, an approval, an irreversible step, access you lack), with your pick, what it changes, the evidence and the risk, in about 30 words. A choice between options gives each option's gain and cost. Work you can still do yourself does not belong here, and never invent a decision to fill the list.
3. Add a small diagram only where a picture explains faster than words, such as how parts connect or a before and after: at most six boxes, never a status list drawn as boxes.
