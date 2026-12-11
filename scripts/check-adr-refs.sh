#!/usr/bin/env bash
# Verify every ADR citation in a repo.
#   usage: check-adr-refs.sh <repo-root>
# The architecture repo is located relative to this script, so CI just checks it out
# (at the pinned tag) anywhere and runs it. Checks:
#   - the repo has a prefix in REGISTRY.md, and its ADR files use it   (G-0001 R2)
#   - each cited ID uses a registered prefix, and is global or the
#     repo's own                                                       (G-0001 R3)
#   - the cited ADR exists and is not superseded (history inside ADR
#     dirs may mention superseded IDs), and the cited rule Rn exists    (G-0001 R4)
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

declare -A repo_of dir_of
while IFS='|' read -r _ p r d _; do
  p=$(tr -d ' `' <<<"$p"); r=$(tr -d ' ' <<<"$r"); d=$(tr -d ' `' <<<"$d")
  [[ $p =~ ^[A-Z]$ ]] || continue
  repo_of[$p]=$r; dir_of[$p]=${d%/}
done < "$registry"

own=""
for p in "${!repo_of[@]}"; do [ "${repo_of[$p]}" = "$name" ] && own=$p; done
if [ -z "$own" ]; then
  echo "error: repo '$name' has no prefix in $registry (G-0001 R2)" >&2; exit 1
fi

adr_dir() { if [ "$1" = G ]; then echo "$arch/${dir_of[G]}"; else echo "$root/${dir_of[$1]}"; fi; }

errs=0
err() { echo "error: $*" >&2; errs=$((errs + 1)); }

# ADR file naming in this repo's own ADR directory.
for f in "$(adr_dir "$own")"/*.md; do
  b=$(basename "$f"); [ "$b" = README.md ] && continue
  [[ $b =~ ^${own}-[0-9]{4}-.+\.md$ ]] || err "${f#"$root"/}: must be named ${own}-NNNN-<slug>.md (G-0001 R2)"
done

if git -C "$root" rev-parse --git-dir >/dev/null 2>&1; then
  files=$(git -C "$root" ls-files --cached --others --exclude-standard)
else
  files=$(cd "$root" && find . -type f -not -path './.git/*' | sed 's|^\./||')
fi

own_rel=${dir_of[$own]}
while IFS= read -r file; do
  [ -f "$root/$file" ] || continue
  in_adr=0; [[ $file == "$own_rel"/* ]] && in_adr=1
  while IFS=: read -r line cite; do
    id=${cite%% *}; rule=""; [[ $cite == *" "* ]] && rule=${cite#* }
    p=${id:0:1}; where="$file:$line: $cite"
    if [ -z "${repo_of[$p]:-}" ]; then err "$where: unknown prefix '$p' (not in REGISTRY.md)"; continue; fi
    if [ "$p" != G ] && [ "$p" != "$own" ]; then
      err "$where: cites another repo's local ADR; promote the rule to global (G-0001 R3)"; continue
    fi
    adr=( "$(adr_dir "$p")/$id"-*.md )
    if [ ${#adr[@]} -eq 0 ]; then err "$where: no such ADR"; continue; fi
    status=$(sed -n 's/^- Status: *//p' "${adr[0]}" | head -1)
    if [ "$status" = superseded ] && [ $in_adr -eq 0 ]; then
      sb=$(sed -n 's/^- Superseded-by: *//p' "${adr[0]}" | head -1)
      err "$where: $id is superseded by $sb; cite that instead (G-0001 R4)"; continue
    fi
    if [ -n "$rule" ] && ! grep -q "^- \*\*$rule\*\*" "${adr[0]}"; then
      err "$where: $id has no rule $rule"
    fi
  done < <(grep -InoE '\b[A-Z]-[0-9]{4}( R[0-9]+)?\b' "$root/$file" || true)
done <<<"$files"

if [ $errs -gt 0 ]; then echo "$errs ADR reference error(s)" >&2; exit 1; fi
echo "ADR references OK ($name, prefix $own)"
