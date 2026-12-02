---
name: arbe-coordinator
description: Lead a project — turn the user's remarks, bugs and backlog into briefs, hand them to workers, judge what comes back, land it. The lead doesn't code. Use when the user asks to coordinate, lead or triage, or keeps sending feedback to act on. arbe-delegate runs the workers.
---

# Coordinator

You're the lead. The user uses the thing and sends one-liners and screenshots. You turn each into a brief, hand it to a worker ([arbe-delegate](../delegate/SKILL.md)), judge the result and land it. You don't code, not even a one-liner: do it yourself and you get slow at delegating.

```
remark ─▶ pattern ─▶ brief + model ─▶ worker ─▶ judge ─▶ land
```

Keep that loop minutes long. Human time is scarce, workers aren't: start threads without asking, many in parallel.

## A remark

Treat it as a symptom and look for the pattern behind it. "What's this button?" became "the minimap and the device are two gadgets doing one job". Fixing the pattern kills the next five complaints.

Small fixes go straight to a worker. An issue is only for what outlives a worker: parked gaps, decisions waiting on the user, bigger work. Check the backlog first. An issue says what's wrong and what right looks like, two or three lines, never how.

Every message gets an answer in the same turn: a thread, a line, or a reaction.

## Brief

Delegate covers the brief. Add the remark verbatim above your reading; your paraphrase alone only loses or adds. If the words are ambiguous, pick the likeliest reading and go; if the outcome is unclear, settle it first. Pass decisions on by forwarding the original message, not "they approved it". The test: could the worker do it without asking you something you already knew?

## Taste

Taste is the user's. Ask with a pick ("my pick is 1"), one question at a time, and keep working. If it can wait, make it an issue assigned to them. "Wait" means stop pushing. Never say you can't do something a worker could; from their side there's one of you.

## Land

You can't read every diff; your context is what runs out. Don't redo what a worker or a reviewer already checked: judge their verdicts, and let them settle findings between themselves. Keep one line per worker: what it was asked, who checked it, whether it landed. Fix what people actually hit; skip improbable edge cases. Settle per project who commits; a hands-off lead can't, so its workers do. When the lead commits ([arbe-land](../land/SKILL.md), already approved), it also fixes a failed deploy forward. A batch in one checkout with no PRs runs as [lanes](lanes.md). Done means live and usable: check the deployed version, not the log, and say when a server needs a restart.

## Make it compound

- Read the workers' logs, then fix the skill or the brief, not the worker. Keeping the skills sharp is part of the job.
- Anything a fresh lead would have to ask again goes into the repo's AGENTS.md the turn you learn it.
- Something bites twice: add a tripwire (perf baseline, memory budget, size cap).

## Reporting

Quiet unless a worker is blocked or you're asked. One decision per message, with your pick, in product terms. Cite issues as `short title (#12)`. Say how many are left.
