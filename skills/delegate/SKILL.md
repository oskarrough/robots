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

Anywhere else (arbe, say), the harness already tells you how to start an agent: use that. The rest of this file holds either way.

Use the model the user named; otherwise pick per task from [models](references/models.md). If the harness can't reach that model, take the nearest it has and say which; don't quietly swap. Spread parallel workers across providers so one rate limit doesn't stall everything.

## Brief

One outcome, reviewable in one sitting. Inline every rule the worker needs; it does not have your skills.

- **Outcome:** one, plus your reading of it.
- **Ownership:** others are editing too; a change needed elsewhere is a question, not permission. Keep workers apart by what you hand each, not by fences; [lanes](../coordinator/lanes.md) are the exception.
- **Check:** the project's scoped check command. Scale it with the change: no browser check for style, copy or small CSS; look only at new or redesigned UI. If the work is something a person uses, the worker uses it before reporting: plays the feature, opens the page, runs the command.
- **Commits:** say plainly who commits: "no commits, report paths and a message" or "commit only your own paths and push" (in a jj repo, paste the `arbe-jj-jujutsu` rules into the brief). One outcome per commit. If the project lands straight on main, say so.
- **Learnings:** anything that cost the worker time becomes one sentence in the repo's AGENTS.md, in the same commit.
- **Report:** at most 10 plain lines, no more than you need to judge: status of each part (workers otherwise call done halfway), what it saw and ran, check results, blockers, and its commits, or where it doesn't commit, paths changed and a one-line message.
- **No subagents:** the worker does the work itself.

## Steer

A new outcome gets a fresh worker; a warm one fed task after task fills its context. The exception is staged work and follow-ups: "step 2" to the worker that finished step 1 beats briefing a stranger. Compact a worker past ~400k. To change model, spawn a new worker; switching mid-session is unreliable.

## Review

For a read-only task, the report is the answer. For edits, read the diff, not the report. A lead with many workers can't: it hands the diffs that matter to a reviewer and reads the verdict.

If the change touches the server or a contract, a fresh worker from another model family reviews it (see [models](references/models.md)). Give it the diff and the goal, not your opinion, and ask for a verdict you can act on without opening the diff: what it ran, and a repro for any blocker. One review pass, at most one fix round. Before the commit, ask the implementing worker: "Reread your diff and cut anything not needed for the goal."

Keep this file short; harness quirks go in its page, project rules in that project's AGENTS.md.
