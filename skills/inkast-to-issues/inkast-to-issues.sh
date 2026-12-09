#!/usr/bin/env bash
# File every string in a repo's inkast inbox as its own GitHub issue, then delete the string.
# The no-model version of SKILL.md, for scheduled runs: no spam filter, and the title is
# the first line of the string that isn't a URL. Autobot's triage sorts out the rest.
# Prints nothing when the inbox is empty, so a bb script automation records a silent tick.
#
# Usage: inkast-to-issues.sh <repo-dir>    (the dir holding autobot.toml)
set -euo pipefail

dir=${1:?usage: inkast-to-issues.sh <repo-dir>}
cd "$dir"

# repo, inbox.key, inbox.label, github_username as tab-separated fields.
IFS=$'\t' read -r repo key label user < <(python3 -I -c '
import tomllib, sys
c = tomllib.load(open("autobot.toml", "rb"))
i = c.get("inbox") or {}
print("\t".join([c.get("repo", ""), i.get("key", ""), i.get("label", ""), c.get("github_username", "")]))
')
[ -n "$repo" ] && [ -n "$key" ] || exit 0

set -a; . "${key/#\~/$HOME}"; set +a  # INKAST_ID, INKAST_WRITE, INKAST_KEY. Never print them.

# Use curl: inkast answers Python's urllib with 403.
strings=$(curl -sf -H "Authorization: Bearer $INKAST_KEY" "$INKAST_WRITE")
[ "$(jq length <<<"$strings")" -gt 0 ] || exit 0

if [ -n "$user" ]; then
	GH_TOKEN=$(env -u GH_TOKEN -u GITHUB_TOKEN GH_CONFIG_DIR="$HOME/.config/gh-$user" gh auth token)
	export GH_TOKEN
fi

label_args=()
if [ -n "$label" ]; then
	gh label create "$label" -R "$repo" >/dev/null 2>&1 || true
	label_args=(--label "$label")
fi

# Oldest first. Issue first, delete second: a crash loses nothing, and the marker
# keeps a rerun from filing twice.
jq -c 'sort_by(.time)[]' <<<"$strings" | while read -r s; do
	id=$(jq -r .id <<<"$s")
	text=$(jq -r .text <<<"$s")
	marker="inkast:$INKAST_ID/$id"

	url=$(gh issue list -R "$repo" --state all --search "\"$marker\" in:body" --json url --jq '.[0].url // ""')
	if [ -z "$url" ]; then
		first=$(grep -v -E '^\s*(https?://\S+)?\s*$' <<<"$text" | head -1 || true)
		title=$(awk '{ n = NF > 10 ? 10 : NF; for (i = 1; i <= n; i++) printf "%s%s", $i, (i < n ? " " : ""); if (NF > 10) printf "…" }' <<<"${first:-Feedback}")
		body="$(sed 's/^/> /' <<<"$text")

$marker"
		url=$(gh issue create -R "$repo" --title "$title" --body "$body" "${label_args[@]}")
	fi

	curl -sf -X DELETE -H "Authorization: Bearer $INKAST_KEY" "$INKAST_WRITE/$id" >/dev/null
	echo "- $id → $url"
done
