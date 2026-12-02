# Delegate: models

Volatile: update it when a model surprises you.

Each route is provider / model / reasoning level, written `provider/model:level`. How to pass it is on your harness's page, or in the harness's own model picker.

## Fast to smart

All providers, in three tiers. Claude is in order within each; the rest are placed by tier only.

- **Fast:** GPT-6 Luna, DeepSeek V4.1 Flash, GPT-6.1 Terra, GPT-6.2 Sol low, Sonnet 5 low.
- **Middle:** Sonnet 5 medium, Opus 5.5 low, GPT-6.2 Sol medium and up, Sonnet 5 high.
- **Smart:** Opus 5.5 medium and Gemini 4 Neon side by side, Opus 5.5 high, GPT-6.2 Astra, Fable 6.2.

Neon's route in pi is `antigravity/gemini-4-neon`; t3 offers it directly.

Pick by how much thinking the job needs, not by its kind: copy and design need judgment too. The fast tier is for speed over judgment, never for copy or anything that has to reason. A job that grows moves up the scale.

## By job

- **Code:** `claude-code/claude-opus-5-5:medium`, the default worker and clearly the best coder (bare `claude-opus-5-5` is ambiguous across providers). High, or `claude-code/claude-fable-6-2`, for hard reasoning and anything touching stored data, security or concurrency. Fable is chatty in code; trim its comments. Fable 5.2 is the older option.
- **Taste, architecture, UI, copy:** Opus 5.5, medium or higher. Self-critical, uses its own feature, resolves its own conflicts.
- **Design thinking, second views:** `openai-codex/gpt-6.2-astra`. Strong but expensive; use it where another point of view adds something.
- **Cheap, well-defined passes:** `openrouter/deepseek/deepseek-v4.1-flash-1017`, high. Clean work, files its own follow-ups, absurd value.
- **Recon, scouting, tedious clear things:** `openai-codex/gpt-6-luna:high`, right every time; low got facts wrong in 1 of 3 runs. Not for coding.
- **Copywriting:** Claude models are the best at it. Anyone can write docs and issue text.

`gpt-6.1-terra` is fast but stops halfway and skips the perf check; only with an explicit done list. Never use Grok models.

## Review

`openai-codex/gpt-6.2-sol`, medium or high as the change deserves: very cheap and a good reviewer, so use it freely, second opinions included. On a vague ask it never checks the goal; give it a concrete one.

The reviewer is never the builder's family: Sol reviews Claude's work, Opus reviews GPT's.

## Billing

The provider decides the bill. In pi, `claude-code` and `openai-codex` run on subscriptions; `anthropic` and `openrouter` bill per token. Prefer the subscription route.
