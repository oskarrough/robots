# Pick

`autobot` with no signal: choose the issues that need a run and start one `autobot #<n>` worker each. Read `autobot.toml` for `repo`, `orchestrator`, `max_threads`, `github_username` and `hold`. Don't add or change labels; each worker does.

Pick (a) new issues, (b) waiting issues, and held issues, where a trusted human spoke last, (c) blocked issues whose blockers have all closed:

```sh
# (a) open, untouched by autobot, filed by someone with access, not blocked
gh api --paginate repos/<repo>/issues --jq '.[]
  | select(.pull_request | not)
  | select(.author_association | test("OWNER|MEMBER|COLLABORATOR"))
  | select(.issue_dependencies_summary.blocked_by == 0)
  | select([.labels[].name] | index("autobot") | not)
  | "\(.number) \(.created_at)"'
# (b) open and waiting or held; the last comment is a collaborator's, not autobot's
gh issue list -R <repo> --state open --label autobot --limit 1000 \
  --search "label:question,needs-repro,blocked,fix-pending,<each hold label, inbox.label by default>" --json number,comments \
  --jq '.[] | select(.comments | length > 0) | select(.comments | last
    | (.authorAssociation | test("OWNER|MEMBER|COLLABORATOR"))
    and .author.login != "<github_username>"
  ) | .number'
# (c)
gh api --paginate 'repos/<repo>/issues?labels=autobot,blocked' --jq '.[]
  | select(.issue_dependencies_summary.blocked_by == 0) | .number'
```

(b) has no time window on purpose: the last comment is the cursor. Only a collaborator counts as a human, since a public repo takes comments from anyone, and autobot's own account doesn't; without one, test `(.body | startswith("🤖") | not)` instead of the login. A human reply waits until a run answers it, however long nothing ran, and an issue nobody answers is skipped on every run for the cost of the one query. Skip issues whose `autobot #<n>` worker is still running (ask your harness the way [arbe-delegate](../delegate/SKILL.md)'s page says; its `: fix` and `: verify` workers don't count). Oldest first, until `max_threads` are running; the rest wait for the next run.

Each run gets a fresh worker; the issue and the report carry the state, not an old worker's context. Before starting one, archive the idle `autobot #<n>` workers an earlier run left for that issue, with their `: fix` and `: verify` children, so each issue shows one. Start each through arbe-delegate, fire and forget: the workers outlive this run and report on the issue, so don't wait on them. In bb, spawn them with `--parent-self --parent-notifications off` and `--machine` set to the first of `bb.machine` that `bb machine list` shows connected, so every worker folds under the loop's thread instead of filling the sidebar. Name it `autobot #<n>`, on the `orchestrator` model (`"<provider> <model> <level>"`), and brief it with only `/arbe-autobot https://github.com/<repo>/issues/<n>`.

Scheduled runs use `pick.sh <repo-dir> [parent-thread-id]` next to this file instead: the same queries and rules with no model, printing nothing when there's nothing new. Change both together. Without `orchestrator`, its workers get the bb project's default model.

Every run reads GitHub fresh; an earlier run in this session isn't the current state. Final chat: a Markdown list, one `- #<n> → <its id or link>` per worker, then the issues left waiting for a slot, or "nothing new".

## autobot.toml

Settings live in `autobot.toml` in the repo root. Only `repo` is required.

```toml
repo = "owner/name"                                   # GitHub repo that gets the issues
inbox = { inkast = "x7k2q9mf", key = ".env.local", label = "player-feedback" }   # arbe-inkast-to-issues; key is a gitignored env file in the repo root; omit without a feedback form
bb = { project = "proj_abc123", machine = ["office-linux", "home-wsl", "hetzner"] }   # bb only: where workers start, first connected wins (`bb machine list`); `bb project list`
orchestrator = "claude-code claude-sonnet-5-5 low"    # each autobot #n worker
fix = "claude-code claude-opus-5-5 high"              # fix worker; omit to use the orchestrator's
verify = "claude-code claude-opus-5-5 high"           # verify worker; omit likewise
max_threads = 3                                       # autobot #n workers running at once
github_username = "oskbot"                            # optional: post and push as this account, logged in under ~/.config/gh-<name>
hold = ["player-feedback"]                            # issues with these labels stop after triage until a collaborator replies; defaults to inbox.label, [] lets feedback go straight to fix
```
