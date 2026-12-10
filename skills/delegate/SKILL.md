---
name: arbe-delegate
description: Hand one outcome to a worker agent on a model you pick — brief, steer, review. Works in any harness that can start another agent. Use when work is worth another agent's context, not for small edits you already understand.
---

Delegate a task to a worker: another coding agent with its own context. You own the design and the review; the worker owns one outcome. A lead (arbe-coordinator) delegates even the small edits.

## Spawn

All this needs from your harness is a way to start another agent on a chosen model with a brief, and to get its final message back. Three harnesses need a page for the commands:

- `BB_THREAD_ID` set: [bb](references/bb.md). Takes precedence over herdr when both are set.
- `HERDR_ENV=1`: [herdr](references/herdr.md)
- t3 tools (`delegate_task`) available: [t3](references/t3.md)

Anywhere else, the harness already tells you how to start an agent: use that.

Use the model the user named; otherwise pick per task from [models](references/models.md). If the harness can't reach that model, take the nearest it has and say which; don't quietly swap. Spread parallel workers across providers so one rate limit doesn't stall everything.

## Brief

One outcome, reviewable in one sitting, not the steps. The worker has the repo's rules but not your skills or context.

- **Outcome:** what changes, plus your reading of it.
- **Why:** only when it changes how the worker would do it.
- **Appetite:** small, medium or large; checks scale with it, per the repo's rules. Don't paste a check ritual.
- **Done when:** what proves it, measurable ("10x faster", not "optimize").
- **No-gos:** only real ones. Others are editing too: a change needed elsewhere is a question, not permission.
- **Hand back:** at most 10 plain lines: status of each part (workers otherwise call done halfway), what it ran, blockers, and its commits, or paths and a one-line message if it doesn't commit. Say who commits and whether it pushes.
- A solution only when it's already known. The worker does the work itself, no subagents.

## Steer

A new outcome gets a fresh worker; a warm one fed task after task fills its context. The exception is staged work and follow-ups: "step 2" to the worker that finished step 1 beats briefing a stranger. To change model, spawn a new worker; switching mid-session is unreliable.

## Review

For a read-only task, the report is the answer. For edits, read the diff, not the report. A lead with many workers can't: it hands the diffs that matter to a reviewer and reads the verdict.

If the change touches a contract or stored data, a fresh worker from another model family reviews it (see [models](references/models.md)). Give it the diff and the goal, not your opinion, and ask for a verdict you can act on without opening the diff: what it ran, and a repro for any blocker. One review pass; a second only if the first found a blocker. Before the commit, ask the implementing worker: "Reread your diff and cut anything not needed for the goal."

Keep this file short; harness quirks go in its page, project rules in that project's AGENTS.md.
