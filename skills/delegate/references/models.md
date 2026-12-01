# Delegate: models

Volatile. Prices and field notes live in his `llm-model-tierlist` note.

Each route is provider / model / reasoning level. In herdr that's the tail `--kind pi -- --provider <p> --model <m> --thinking <level>`, or `--kind claude -- --model opus --effort high` for Claude. In bb, `--provider --model --reasoning-level`. In t3, `target.options`.

## Claude, fast to smart

Sonnet 5 low, Sonnet 5 medium, Opus 5.5 low, Sonnet 5 high, Opus 5.5 medium, Opus 5.5 high, Fable 6.2.

Pick by how much thinking the job needs, not by its kind: copy and design need judgment too. Sonnet low is for speed over judgment, never for copy or anything that has to reason. A job that grows moves up the scale.

## By job

- **Code:** `claude-code/claude-opus-5-5:medium`, the default worker and clearly the best coder (bare `claude-opus-5-5` is ambiguous across providers). High, or `claude-code/claude-fable-6-2`, for hard reasoning and anything touching stored data, security or concurrency. Fable is chatty in code; trim its comments. Fable 5.2 is the older option.
- **Taste, architecture, UI, copy:** Opus 5.5, medium or higher. Self-critical, uses its own feature, resolves its own conflicts.
- **Design thinking, second views:** `openai-codex/gpt-6.2-astra`. Strong but expensive; use it where another point of view adds something.
- **Cheap, well-defined passes:** `openrouter/deepseek/deepseek-v4.1-flash-1017`, high. Clean work, files its own follow-ups, absurd value. Never for words.
- **Recon, scouting, tedious clear things:** `openai-codex/gpt-6-luna:high`, right every time in the test; low got facts wrong in 1 of 3 runs. Not for coding.
- **Words** (copy, docs, issue text): Claude models only.

`gpt-6.1-terra` is fast but stops halfway and skips the perf check; only with an explicit done list. Never use Grok models.

The speed numbers here come from one 36-run read-only test on a vague styling question.

## Review

`openai-codex/gpt-6.2-sol`: very cheap and a good reviewer, so use it freely, second opinions included. On a vague ask it never checks the goal; give it a concrete one.

A different family from the builder: Sol reviews Claude-built work, Opus reviews GPT-built work.

## Notes

- `openai-codex` and Claude bill subscriptions; `openrouter` bills per token. Claude's `opus` alias picks the latest Opus.
- A fast "done" seconds after a big brief on `openai-codex` means the sub quota is out: respawn elsewhere and tell Oskar.
- Switching a model mid-session is unreliable; spawn a new worker.
- Compact workers past ~400k.
