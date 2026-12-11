#!/usr/bin/env bash
# Verify ADR files and every ADR citation in a repo.
#   usage: check-adr-refs.sh <repo-root>
# All ADRs live in the architecture repo (G-0005 R1), which is located relative to
# this script: CI checks it out (at main; ADRs are append-only) and runs the script
# against the repo being checked.
#
# In every repo:
#   - the repo has a row in REGISTRY.md                                 (G-0005 R2)
#   - every cited ID has a registered prefix, and is global or the
#     citing scope's own                                                (G-0005 R3)
#   - the cited ADR and rule Rn exist
#   - outside adr/, the cited ADR is accepted                           (G-0005 R7)
# In a code repo: no ADR files (docs/adr/)                              (G-0005 R1)
# In the architecture repo, for every ADR file:
#   - lives in a registered directory and is named <PREFIX>-NNNN-<slug>.md
#   - Status is proposed|accepted|rejected|withdrawn|superseded
#   - rejected/withdrawn have an "## Outcome" section                   (G-0005 R6)
#   - superseded names its successor
#   - any "## Discussion archive" is wrapped in <!-- adr-discussion:start --> .. <!-- adr-discussion:end -->
#     (content inside that block is excluded from metadata/rule/citation checks)
#
# A line containing "adr-check:ignore" is skipped (for docs that name non-citable
# ADRs as examples; use sparingly, reviewers should question each one).
#
# Override the repo name with ADR_REPO_NAME if the origin remote is unusual.
set -euo pipefail
shopt -s nullglob

root=$(cd "${1:-.}" && pwd)
arch=$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)
registry="$arch/REGISTRY.md"

url=$(git -C "$root" remote get-url origin 2>/dev/null || true)
name=${url##*/}; name=${name%.git}
[ -n "$name" ] || name=$(basename "$root")
name=${ADR_REPO_NAME:-$name}

# REGISTRY.md rows: | `P` | `adr/<dir>/` | repo | status |
declare -A dir_of prefix_of_dir repo_of
while IFS='|' read -r _ p d r _; do
  p=$(tr -d ' `' <<<"$p"); d=$(tr -d ' `' <<<"$d"); r=$(tr -d ' ' <<<"$r")
  [[ $p =~ ^[A-Z]$ ]] || continue
  d=${d%/}; dir_of[$p]=$d; prefix_of_dir[$d]=$p; repo_of[$p]=$r
done < "$registry"

own=""
for p in "${!repo_of[@]}"; do [ "${repo_of[$p]}" = "$name" ] && own=$p; done
if [ -z "$own" ]; then
  echo "error: repo '$name' has no row in $registry (G-0005 R2)" >&2; exit 1
fi

errs=0
err() { echo "error: $*" >&2; errs=$((errs + 1)); }
# Emit file contents with any <!-- adr-discussion:start -->..<!-- adr-discussion:end -->
# block blanked out (preserving line numbers) so archived PR comments are not parsed as
# ADR metadata, rules, or citations.
strip_discussion() {
  awk '
    /^<!-- adr-discussion:start -->/ { in_disc = 1; print ""; next }
    /^<!-- adr-discussion:end -->/   { in_disc = 0; print ""; next }
    in_disc { print ""; next }
    { print }
  ' "$1"
}
status_of() { strip_discussion "$1" | sed -n 's/^- Status: *//p' | head -1; }

is_arch=0; [ "$root" = "$arch" ] && is_arch=1

if [ $is_arch -eq 0 ]; then
  for f in "$root"/docs/adr/*.md; do
    err "${f#"$root"/}: code repos hold no ADRs; move it to the architecture repo (G-0005 R1)"
  done
else
  for d in "$arch"/adr/*/; do
    d=${d%/}; rel=${d#"$arch"/}
    p=${prefix_of_dir[$rel]:-}
    if [ -z "$p" ]; then err "$rel/: directory not registered in REGISTRY.md (G-0005 R2)"; continue; fi
    for f in "$d"/*.md; do
      b=$(basename "$f"); [ "$b" = README.md ] && continue
      fr=${f#"$arch"/}
      [[ $b =~ ^${p}-[0-9]{4}-.+\.md$ ]] || err "$fr: must be named ${p}-NNNN-<slug>.md (G-0005 R2)"
      if grep -q '^<!-- adr-discussion:start -->' "$f"; then
        grep -q '^<!-- adr-discussion:end -->' "$f" || err "$fr: unclosed <!-- adr-discussion:start --> block"
      elif grep -q '^## Discussion archive' "$f"; then
        err "$fr: '## Discussion archive' must be wrapped in <!-- adr-discussion:start --> .. <!-- adr-discussion:end -->"
      fi
      s=$(status_of "$f")
      case $s in
        proposed|accepted) ;;
        rejected|withdrawn) strip_discussion "$f" | grep -q '^## Outcome' || err "$fr: $s ADR needs an '## Outcome' section (G-0005 R6)" ;;
        superseded) sb=$(strip_discussion "$f" | sed -n 's/^- Superseded-by: *//p' | head -1)
                    [[ $sb =~ ^[A-Z]-[0-9]{4}$ ]] || err "$fr: superseded ADR must name its successor in Superseded-by" ;;
        *) err "$fr: invalid Status '$s'" ;;
      esac
    done
  done
fi

if git -C "$root" rev-parse --git-dir >/dev/null 2>&1; then
  files=$(git -C "$root" ls-files --cached --others --exclude-standard)
else
  files=$(cd "$root" && find . -type f -not -path './.git/*' | sed 's|^\./||')
fi

while IFS= read -r file; do
  [ -f "$root/$file" ] || continue
  # The citing scope: an ADR directory in the architecture repo cites as its own
  # prefix and may mention non-accepted ADRs (history); everything else is the repo.
  scope=$own; in_adr=0
  if [ $is_arch -eq 1 ] && [[ $file == adr/*/* ]]; then
    d=${file#adr/}; d="adr/${d%%/*}"
    scope=${prefix_of_dir[$d]:-$own}; in_adr=1
  fi
  while IFS=: read -r line cite; do
    id=${cite%% *}; rule=""; [[ $cite == *" "* ]] && rule=${cite#* }
    p=${id:0:1}; where="$file:$line: $cite"
    if [ -z "${dir_of[$p]:-}" ]; then err "$where: unknown prefix '$p' (not in REGISTRY.md)"; continue; fi
    if [ "$p" != G ] && [ "$p" != "$scope" ]; then
      err "$where: relies on another repo's local ADR; promote the rule to global (G-0005 R3)"; continue
    fi
    adr=( "$arch/${dir_of[$p]}/$id"-*.md )
    if [ ${#adr[@]} -eq 0 ]; then err "$where: no such ADR"; continue; fi
    s=$(status_of "${adr[0]}")
    if [ $in_adr -eq 0 ] && [ "$s" != accepted ]; then
      case $s in
        superseded) err "$where: $id is superseded by $(strip_discussion "${adr[0]}" | sed -n 's/^- Superseded-by: *//p' | head -1); cite that instead (G-0005 R7)" ;;
        proposed)   err "$where: $id is not decided yet; merge its ADR PR first (G-0005 R6)" ;;
        *)          err "$where: $id was $s; it cannot be cited (G-0005 R7)" ;;
      esac
      continue
    fi
    if [ -n "$rule" ] && ! strip_discussion "${adr[0]}" | grep -q "^- \*\*$rule\*\*"; then
      err "$where: $id has no rule $rule"
    fi
  done < <({ if [ $in_adr -eq 1 ]; then strip_discussion "$root/$file" | grep -In -v 'adr-check:ignore'; else grep -In -v 'adr-check:ignore' "$root/$file"; fi; } 2>/dev/null \
             | grep -oE '^[0-9]+:|\b[A-Z]-[0-9]{4}( R[0-9]+)?\b' \
             | awk '/^[0-9]+:$/ { n = $0; next } { print n $0 }' || true)
done <<<"$files"

if [ $errs -gt 0 ]; then echo "$errs ADR error(s)" >&2; exit 1; fi
echo "ADRs OK ($name, prefix $own)"
