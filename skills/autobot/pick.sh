#!/usr/bin/env bash
# Pick as a script, for scheduled runs: find the issues that need a run and start one
# fresh `autobot #<n>` bb thread each. Same queries and rules as pick.md; the judging
# happens in each worker's triage, not here. Prints nothing when there's nothing new,
# so a bb script automation records a silent tick.
#
# Usage: pick.sh <repo-dir> [parent-thread-id]
#   repo-dir   the dir holding autobot.toml
#   parent     optional thread the workers fold under in the sidebar (never woken)
# PICK_DRY_RUN=1 prints what it would archive and start instead of doing it.
set -euo pipefail

run() { if [ -n "${PICK_DRY_RUN:-}" ]; then echo "would: $*" >&2; echo "{}"; else "$@"; fi; }

dir=${1:?usage: pick.sh <repo-dir> [parent-thread-id]}
parent=${2:-}
cd "$dir"

# repo, bb.project, machines (comma-separated), orchestrator, max_threads, github_username, hold labels
IFS=$'\t' read -r repo project machines orchestrator max user hold < <(python3 -I -c '
import tomllib
c = tomllib.load(open("autobot.toml", "rb"))
bb = c.get("bb") or {}
m = bb.get("machine") or []
m = [m] if isinstance(m, str) else m
hold = c.get("hold", [(c.get("inbox") or {}).get("label")] if (c.get("inbox") or {}).get("label") else [])
print("\t".join([c.get("repo", ""), bb.get("project", ""), ",".join(m), c.get("orchestrator", ""),
                 str(c.get("max_threads", 3)), c.get("github_username", ""), ",".join(hold) or "-"]))
')
[ "$hold" = "-" ] && hold=""
[ -n "$repo" ] && [ -n "$project" ] || { echo "autobot.toml needs repo and bb.project" >&2; exit 1; }

# (a) open, untouched by autobot, filed by someone with access, not blocked
a=$(gh api --paginate "repos/$repo/issues" --jq '.[]
  | select(.pull_request | not)
  | select(.author_association | test("OWNER|MEMBER|COLLABORATOR"))
  | select(.issue_dependencies_summary.blocked_by == 0)
  | select([.labels[].name] | index("autobot") | not)
  | .number')

# (b) waiting or held, and a collaborator who isn't autobot spoke last
# Comments from before github_username was set carry the 🤖 instead, so test both.
not_bot='(.body | startswith("🤖") | not)'
[ -n "$user" ] && not_bot+=" and .author.login != \"$user\""
b=$(gh issue list -R "$repo" --state open --label autobot --limit 1000 \
	--search "label:question,needs-repro,blocked,fix-pending${hold:+,$hold}" --json number,comments \
	--jq ".[] | select(.comments | length > 0) | select(.comments | last
	  | (.authorAssociation | test(\"OWNER|MEMBER|COLLABORATOR\")) and $not_bot) | .number")

# (c) blocked, and every blocker has closed
c=$(gh api --paginate "repos/$repo/issues?labels=autobot,blocked" --jq '.[]
  | select(.issue_dependencies_summary.blocked_by == 0) | .number')

candidates=$(printf '%s\n' $a $b $c | sort -nu)
[ -n "$candidates" ] || exit 0

threads=$(bb thread list --project "$project" --json --limit 1000)
# `autobot #<n>` workers still busy; their `: fix` and `: verify` children don't count.
running=$(jq -r '.[] | select(.status != "idle" and .status != "error")
  | .title | select(test("^autobot #[0-9]+$")) | ltrimstr("autobot #")' <<<"$threads")
slots=$(( max - $(grep -c . <<<"$running" || true) ))

todo=$(grep -vxF -f <(printf '%s\n' $running) <<<"$candidates" || true)
[ -n "$todo" ] && [ "$slots" -gt 0 ] || exit 0

# The project's main checkout on the first listed machine that's connected. Without an
# explicit environment, bb would start each worker in a fresh worktree.
env=$(jq -nr --arg want "$machines" \
	--argjson hosts "$(bb machine list --json)" \
	--argjson envs "$(bb environment list --project "$project" --status ready --json)" '
  ($want | split(",")) | map(. as $m | $hosts[] | select(.name == $m and .status == "connected") | .id)
  | map(. as $h | $envs[] | select(.hostId == $h and (.isWorktree | not)) | .id) | first // ""')
[ -n "$env" ] || { echo "no connected machine in [$machines] has a main checkout of $repo" >&2; exit 1; }

model_args=()
if [ -n "$orchestrator" ]; then
	read -r provider model level <<<"$orchestrator"
	model_args=(--provider "$provider" --model "$model" ${level:+--reasoning-level "$level"})
fi
parent_args=()
[ -n "$parent" ] && parent_args=(--parent-thread "$parent" --parent-notifications off)

started=() waiting=()
for n in $todo; do
	if [ "$slots" -le 0 ]; then waiting+=("#$n"); continue; fi

	# Archive the idle workers an earlier run left for this issue, children first.
	for old in $(jq -r --arg t "autobot #$n" '.[] | select(.title == $t) | .id' <<<"$threads"); do
		for child in $(jq -r --arg p "$old" '.[] | select(.parentThreadId == $p) | .id' <<<"$threads"); do
			run bb thread archive "$child" >/dev/null
		done
		run bb thread archive "$old" >/dev/null
	done

	id=$(run bb thread spawn --project "$project" --environment "$env" --title "autobot #$n" \
		"${model_args[@]}" "${parent_args[@]}" \
		--prompt "/arbe-autobot https://github.com/$repo/issues/$n" --json | jq -r '.thread.id // .id')
	started+=("- #$n → $id")
	slots=$((slots - 1))
done

printf '%s\n' "${started[@]}"
[ ${#waiting[@]} -eq 0 ] || echo "Waiting for a slot: ${waiting[*]}"
