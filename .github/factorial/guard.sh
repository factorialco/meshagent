#!/usr/bin/env bash
# guard.sh patch   fail unless HEAD is official code plus changes to the allowed files only
# guard.sh news    fail when the official repository published a release newer than the one we contain
# The newest official release we contain and the allowed files are in upstream.json, next to this script.
set -euo pipefail
cd "$(git rev-parse --show-toplevel)"

state=.github/factorial/upstream.json
repository="$(jq -r .repository "$state")"
tag="$(jq -r .tag "$state")"
failed=0
bad() { echo "✗ $1" >&2; [[ -z "${GITHUB_ACTIONS:-}" ]] || echo "::error::$1"; failed=1; }

patch() {
  # Read the official code from its own repository, never from a branch or tag in this one.
  local official
  git fetch --quiet --no-tags "https://github.com/$repository.git" refs/heads/master
  official="$(git merge-base FETCH_HEAD HEAD)"
  git fetch --quiet --no-tags "https://github.com/$repository.git" "refs/tags/$tag"
  git merge-base --is-ancestor 'FETCH_HEAD^{commit}' "$official" || bad "HEAD does not contain $repository $tag"

  local file
  while IFS= read -r -d '' file; do
    jq -e --arg f "$file" '.allowed | index($f) != null' "$state" >/dev/null || bad "$file differs from the official code and is not an allowed file"
  done < <(git diff --no-renames --name-only -z "$official" HEAD)

  local lines max
  max="$(jq -r .max_source_lines "$state")"
  lines="$(git diff --no-renames --numstat "$official" HEAD -- . ':!.github' ':!FACTORIAL.md' | awk '{n += ($1 == "-" ? 999999 : $1 + $2)} END {print n + 0}')"
  (( lines <= max )) || bad "the patch changes $lines source lines, more than the $max allowed"

  [[ $failed == 0 ]] || exit 1
  echo "✓ HEAD is $repository ${official:0:7} plus $lines changed source lines in allowed files"
}

news() {
  local releases base newer
  releases="$(gh api "repos/$repository/releases?per_page=100")"
  base="$(jq -r --arg t "$tag" '.[] | select(.tag_name == $t) | .published_at' <<<"$releases")"
  [[ -n "$base" ]] || { bad "$tag is not a published release of $repository"; exit 1; }
  newer="$(jq -r --arg d "$base" '[.[] | select((.draft | not) and .published_at > $d) | .tag_name] | join(", ")' <<<"$releases")"
  [[ -z "$newer" ]] || { bad "newer official releases than $tag: $newer. Merge it (FACTORIAL.md)"; exit 1; }
  echo "✓ $tag is the newest official release"
}

case "${1:-}" in
  patch) patch ;;
  news) news ;;
  *) sed -n '2,4p' "$0"; exit 2 ;;
esac
