#!/usr/bin/env bash
# Export a GitHub PR's reviews, comments, labels, and reactions into the bottom
# of an ADR markdown file inside <!-- adr-discussion:start --> .. <!-- adr-discussion:end -->.
#
#   usage: archive-pr-comments.sh <pr-number> <adr-file> [--repo owner/name]
#
# Requires: gh (authenticated), jq.
# Idempotent: re-running replaces any existing <!-- adr-discussion:start --> block
# without touching the ADR body above it.
set -euo pipefail

pr=${1:?usage: archive-pr-comments.sh <pr-number> <adr-file> [--repo owner/name]}
adr_file=${2:?usage: archive-pr-comments.sh <pr-number> <adr-file> [--repo owner/name]}
repo=""

shift 2
while [ $# -gt 0 ]; do
  case "$1" in
    --repo)
      repo=${2:?--repo requires owner/name}
      shift 2
      ;;
    *)
      echo "error: unknown argument '$1'" >&2
      exit 1
      ;;
  esac
done

if [ ! -f "$adr_file" ]; then
  echo "error: ADR file not found: $adr_file" >&2
  exit 1
fi

for cmd in gh jq; do
  if ! command -v "$cmd" >/dev/null 2>&1; then
    echo "error: required tool '$cmd' not found in PATH" >&2
    exit 1
  fi
done

if [ -z "$repo" ]; then
  repo=$(gh repo view --json nameWithOwner -q .nameWithOwner)
fi

tmp_dir=$(mktemp -d)
trap 'rm -rf "$tmp_dir"' EXIT

issue_json="$tmp_dir/issue.json"
reviews_json="$tmp_dir/reviews.json"
comments_json="$tmp_dir/comments.json"
inline_json="$tmp_dir/inline.json"
archive_md="$tmp_dir/archive.md"
out_md="$tmp_dir/out.md"

gh api "repos/$repo/issues/$pr" > "$issue_json"
gh api --paginate --slurp "repos/$repo/pulls/$pr/reviews?per_page=100" | jq 'add // []' > "$reviews_json"
gh api --paginate --slurp "repos/$repo/issues/$pr/comments?per_page=100" | jq 'add // []' > "$comments_json"
gh api --paginate --slurp "repos/$repo/pulls/$pr/comments?per_page=100" | jq 'add // []' > "$inline_json"

pr_title=$(jq -r '.title' "$issue_json")
pr_url=$(jq -r '.html_url' "$issue_json")
pr_author=$(jq -r '.user.login' "$issue_json")
pr_labels=$(jq -r '[.labels[].name] | if length == 0 then "none" else map("`" + . + "`") | join(", ") end' "$issue_json")
pr_reactions=$(jq -r '
  .reactions // {} |
  [
    (if (."+1" // 0) > 0 then "👍 \(."+1")" else empty end),
    (if (."-1" // 0) > 0 then "👎 \(."-1")" else empty end),
    (if (.eyes // 0) > 0 then "👀 \(.eyes)" else empty end),
    (if (.rocket // 0) > 0 then "🚀 \(.rocket)" else empty end),
    (if (.hooray // 0) > 0 then "🎉 \(.hooray)" else empty end),
    (if (.heart // 0) > 0 then "❤️ \(.heart)" else empty end),
    (if (.confused // 0) > 0 then "😕 \(.confused)" else empty end),
    (if (.laugh // 0) > 0 then "😄 \(.laugh)" else empty end)
  ] | if length == 0 then "none" else join(" · ") end
' "$issue_json")

review_count=$(jq 'length' "$reviews_json")
comment_count=$(jq 'length' "$comments_json")
inline_count=$(jq 'length' "$inline_json")
today=$(date -u +%Y-%m-%d)

{
  echo "<!-- adr-discussion:start -->"
  echo "## Discussion archive"
  echo
  echo "<!-- Archived from PR #$pr by scripts/archive-pr-comments.sh."
  echo "     Agents: do not read past the adr-discussion:start marker during normal work."
  echo "     Use scripts/read-adr.sh to read only the decision body. -->"
  echo
  echo "<details>"
  echo "<summary>PR #$pr review discussion ($review_count reviews, $comment_count comments, $inline_count inline comments)</summary>"
  echo
  echo "- **PR**: [#$pr — $pr_title]($pr_url) (opened by @$pr_author)"
  echo "- **Labels**: $pr_labels"
  echo "- **PR reactions**: $pr_reactions"
  echo "- **Archived**: $today"
  echo
  echo "### Reviews & sign-offs"
  echo
  if [ "$review_count" -eq 0 ]; then
    echo "_None._"
  else
    jq -r '
      .[] |
      "- **@\(.user.login)** — `\(.state)` (\(.submitted_at // "" | split("T")[0]))" +
      (if (.body // "" | gsub("^\\s+|\\s+$"; "")) != "" then "\n\n  " + (.body | gsub("\r\n"; "\n") | gsub("\n"; "\n  ")) else "" end)
    ' "$reviews_json"
  fi
  echo
  echo "### Conversation comments"
  echo
  if [ "$comment_count" -eq 0 ]; then
    echo "_None._"
  else
    jq -r '
      .[] |
      (
        .reactions // {} |
        [
          (if (."+1" // 0) > 0 then "👍 \(."+1")" else empty end),
          (if (."-1" // 0) > 0 then "👎 \(."-1")" else empty end),
          (if (.eyes // 0) > 0 then "👀 \(.eyes)" else empty end),
          (if (.rocket // 0) > 0 then "🚀 \(.rocket)" else empty end),
          (if (.hooray // 0) > 0 then "🎉 \(.hooray)" else empty end),
          (if (.heart // 0) > 0 then "❤️ \(.heart)" else empty end),
          (if (.confused // 0) > 0 then "😕 \(.confused)" else empty end),
          (if (.laugh // 0) > 0 then "😄 \(.laugh)" else empty end)
        ] | if length == 0 then "" else " · " + join(" ") end
      ) as $rx |
      "#### @\(.user.login) (\(.created_at | split("T")[0])\($rx))\n\n\(.body | gsub("\r\n"; "\n"))\n"
    ' "$comments_json"
  fi
  echo "### Inline review comments"
  echo
  if [ "$inline_count" -eq 0 ]; then
    echo "_None._"
  else
    jq -r '
      .[] |
      "#### @\(.user.login) on `\(.path):\(.line // .original_line // "?")` (\(.created_at | split("T")[0]))\n\n\(.body | gsub("\r\n"; "\n"))\n"
    ' "$inline_json"
  fi
  echo "</details>"
  echo "<!-- adr-discussion:end -->"
} > "$archive_md"

# Remove any existing discussion archive block and trailing blank lines before appending.
awk '
  /^<!-- adr-discussion:start -->/ { in_disc = 1; next }
  /^<!-- adr-discussion:end -->/   { in_disc = 0; next }
  !in_disc { lines[++n] = $0 }
  END {
    while (n > 0 && lines[n] ~ /^[[:space:]]*$/) n--
    for (i = 1; i <= n; i++) print lines[i]
  }
' "$adr_file" > "$out_md"

printf '\n' >> "$out_md"
cat "$archive_md" >> "$out_md"
mv "$out_md" "$adr_file"

echo "Archived PR #$pr discussion into $adr_file ($review_count reviews, $comment_count comments, $inline_count inline comments)"
