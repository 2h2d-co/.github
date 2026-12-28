#!/usr/bin/env bash
# Validates the organization ruleset files, or compares them with GitHub. Never writes.
set -euo pipefail

org=2h2d-co
cd "$(dirname "${BASH_SOURCE[0]}")/.."

usage() {
	cat <<'USAGE'
Usage: scripts/rulesets.sh check|diff

  check  Validate rulesets/*.json and the README's list of them, offline.
  diff   Compare rulesets/*.json with the live organization rulesets. Needs a
         gh login that can read organization rulesets.

The README lists active rulesets under "Organization rulesets" and inactive ones
under "Proposed rulesets".
USAGE
}

failures=0
fail() {
	printf 'error: %s\n' "$1" >&2
	failures=$((failures + 1))
}

# Prints the ruleset files that one top-level README section links to.
listed() {
	awk -v heading="## $1" '/^## / { found = ($0 == heading) } found' README.md |
		{ grep -oE '\]\(rulesets/[^)]+\.json\)' || true; } |
		sed -E 's/^\]\((.*)\)$/\1/' | LC_ALL=C sort -u
}

contains() {
	grep -Fxq -- "$2" <<<"$1"
}

active=$(listed "Organization rulesets")
proposed=$(listed "Proposed rulesets")
files=(rulesets/*.json)

check() {
	local file name names="" path
	for file in "${files[@]}"; do
		if ! jq -e '
			(.name | type == "string" and length > 0)
			and (.target | IN("branch", "tag", "push"))
			and .source_type == "Organization"
			and (.enforcement | IN("active", "evaluate", "disabled"))
			and (.bypass_actors | type == "array")
			and (.conditions | type == "object")
			and (.rules | type == "array" and length > 0 and all(.[]; .type | type == "string"))
			and (keys - ["bypass_actors", "conditions", "enforcement", "name", "rules", "source_type", "target"] == [])
		' "$file" >/dev/null; then
			fail "$file is not a valid organization ruleset"
			continue
		fi
		if ! jq --indent 2 . "$file" | cmp -s - "$file"; then
			fail "$file is not formatted; run: jq --indent 2 . $file"
		fi
		name=$(jq -r .name "$file")
		if contains "$names" "$name"; then
			fail "$file repeats the ruleset name \"$name\""
		fi
		names+="$name"$'\n'
		if contains "$active" "$file" && contains "$proposed" "$file"; then
			fail "README.md lists $file as both active and proposed"
		elif ! contains "$active" "$file" && ! contains "$proposed" "$file"; then
			fail "README.md does not list $file"
		fi
	done
	while IFS= read -r path; do
		if [[ -n $path && ! -f $path ]]; then
			fail "README.md links to the missing file $path"
		fi
	done <<<"$active"$'\n'"$proposed"
}

diff_live() {
	local file id live name names="" list
	# Sorts object keys and rules, and drops the fields GitHub adds.
	local normalize='{name, target, source_type, enforcement, bypass_actors, conditions, rules: (.rules | sort_by(.type))}'
	list=$(gh api --paginate "orgs/$org/rulesets?per_page=100" --jq '.[] | {id, name}')
	for file in "${files[@]}"; do
		name=$(jq -r .name "$file")
		names+="$name"$'\n'
		id=$(jq -r --arg name "$name" 'select(.name == $name) | .id' <<<"$list")
		if contains "$proposed" "$file"; then
			if [[ -n $id ]]; then
				fail "$file is listed as proposed, but the ruleset exists on GitHub"
			fi
			continue
		fi
		if [[ -z $id ]]; then
			fail "$file is listed as active, but the ruleset does not exist on GitHub"
			continue
		fi
		live=$(gh api "orgs/$org/rulesets/$id")
		if ! diff -u --label "$file" --label "GitHub ruleset $id" \
			<(jq -S "$normalize" "$file") <(jq -S "$normalize" <<<"$live"); then
			fail "$file differs from GitHub"
		fi
	done
	while IFS= read -r name; do
		if [[ -n $name ]] && ! contains "$names" "$name"; then
			fail "the GitHub ruleset \"$name\" has no file in rulesets/"
		fi
	done < <(jq -r .name <<<"$list")
}

case "${1:-}" in
check) check ;;
diff) diff_live ;;
-h | --help | help)
	usage
	exit 0
	;;
*)
	usage >&2
	exit 2
	;;
esac

if ((failures > 0)); then
	exit 1
fi
printf '%s ruleset files passed: %s\n' "${#files[@]}" "$1"
