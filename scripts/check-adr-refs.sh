#!/usr/bin/env bash
# Verify ADR files, OpenSpec Store invariants, diagram coverage, and every ADR citation.
#   usage: check-adr-refs.sh <repo-root>
# All ADRs, living specs, contracts, and changes live in this central OpenSpec Store
# (G-0006 R1), which is located relative to this script: CI checks it out (at main; ADRs
# are append-only) and runs the script against the repo being checked.
#
# In every repo:
#   - the repo has a row in REGISTRY.md                                 (G-0006 R2)
#   - every cited ID has a registered prefix, and is global or within
#     the citing file's allowed repo scope                              (G-0006 R3, R8)
#   - the cited ADR and rule Rn exist
#   - outside adr/, the cited ADR is accepted                           (G-0006 R7)
# In a code repo:
#   - no ADR files (docs/adr/)                                          (G-0006 R1)
#   - no local openspec/specs/ or openspec/changes/                     (G-0006 R1)
#   - openspec/config.yaml points to this store (`store: <id>`)         (G-0006 R1)
# In the architecture store:
#   - .openspec-store/store.yaml declares version and id
#   - every ADR file lives in a registered directory, named <PREFIX>-NNNN-<slug>.md
#   - valid Status, "## Outcome" on rejected/withdrawn, Superseded-by on superseded
#   - well-formed discussion archive markers (content excluded from checks)
#   - openspec/specs/<ns>/ namespaces are `contracts` or registered in REGISTRY.md (G-0006 R8)
#   - every openspec/changes/<id>/proposal.md declares `- Scope:`       (G-0006 R8)
#   - every active repo dir in REGISTRY.md and every contract in
#     openspec/specs/contracts/ is referenced in architecture/system-overview.md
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
declare -A dir_of prefix_of_dir prefix_of_slug repo_of status_of_prefix
while IFS='|' read -r _ p d r st _; do
  p=$(tr -d ' `' <<<"$p"); d=$(tr -d ' `' <<<"$d"); r=$(tr -d ' ' <<<"$r")
  st=$(sed 's/^ *//; s/ *$//' <<<"$st")
  [[ $p =~ ^[A-Z]$ ]] || continue
  d=${d%/}
  slug=${d#adr/}
  dir_of[$p]=$d
  prefix_of_dir[$d]=$p
  prefix_of_slug[$slug]=$p
  repo_of[$p]=$r
  status_of_prefix[$p]=$st
done < "$registry"

own=""
for p in "${!repo_of[@]}"; do [ "${repo_of[$p]}" = "$name" ] && own=$p; done
if [ -z "$own" ]; then
  echo "error: repo '$name' has no row in $registry (G-0006 R2)" >&2; exit 1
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

store_yaml="$arch/.openspec-store/store.yaml"
store_id=""
if [ -f "$store_yaml" ]; then
  store_id=$(sed -n 's/^id:[[:space:]]*//p' "$store_yaml" | head -1 | tr -d "\"' ")
fi

is_arch=0; [ "$root" = "$arch" ] && is_arch=1

if [ $is_arch -eq 0 ]; then
  for f in "$root"/docs/adr/*.md; do
    err "${f#"$root"/}: code repos hold no ADRs; move it to the architecture store (G-0006 R1)"
  done
  if [ -d "$root/openspec/specs" ]; then
    err "openspec/specs/: code repos hold no local living specs; move them to the central OpenSpec Store (G-0006 R1)"
  fi
  if [ -d "$root/openspec/changes" ]; then
    err "openspec/changes/: code repos hold no local changes; draft them in the central OpenSpec Store (G-0006 R1)"
  fi
  cfg="$root/openspec/config.yaml"
  if [ ! -f "$cfg" ]; then
    err "openspec/config.yaml: missing config-only store pointer (G-0006 R1)"
  elif [ -n "$store_id" ]; then
    cfg_store=$(sed -n 's/^store:[[:space:]]*//p' "$cfg" | head -1 | tr -d "\"' ")
    if [ "$cfg_store" != "$store_id" ]; then
      err "openspec/config.yaml: expected 'store: $store_id', found '${cfg_store:-<missing>}' (G-0006 R1)"
    fi
  fi
else
  if [ ! -f "$store_yaml" ]; then
    err ".openspec-store/store.yaml: missing OpenSpec Store metadata (G-0006 R1)"
  else
    grep -q '^version:[[:space:]]*[0-9]' "$store_yaml" || err ".openspec-store/store.yaml: missing numeric 'version:'"
    [ -n "$store_id" ] || err ".openspec-store/store.yaml: missing 'id:'"
  fi

  for d in "$arch"/adr/*/; do
    d=${d%/}; rel=${d#"$arch"/}
    p=${prefix_of_dir[$rel]:-}
    if [ -z "$p" ]; then err "$rel/: directory not registered in REGISTRY.md (G-0006 R2)"; continue; fi
    for f in "$d"/*.md; do
      b=$(basename "$f"); [ "$b" = README.md ] && continue
      fr=${f#"$arch"/}
      [[ $b =~ ^${p}-[0-9]{4}-.+\.md$ ]] || err "$fr: must be named ${p}-NNNN-<slug>.md (G-0006 R2)"
      if grep -q '^<!-- adr-discussion:start -->' "$f"; then
        grep -q '^<!-- adr-discussion:end -->' "$f" || err "$fr: unclosed <!-- adr-discussion:start --> block"
      elif grep -q '^## Discussion archive' "$f"; then
        err "$fr: '## Discussion archive' must be wrapped in <!-- adr-discussion:start --> .. <!-- adr-discussion:end -->"
      fi
      s=$(status_of "$f")
      case $s in
        proposed|accepted) ;;
        rejected|withdrawn) strip_discussion "$f" | grep -q '^## Outcome' || err "$fr: $s ADR needs an '## Outcome' section (G-0006 R6)" ;;
        superseded) sb=$(strip_discussion "$f" | sed -n 's/^- Superseded-by: *//p' | head -1)
                    [[ $sb =~ ^[A-Z]-[0-9]{4}$ ]] || err "$fr: superseded ADR must name its successor in Superseded-by" ;;
        *) err "$fr: invalid Status '$s'" ;;
      esac
    done
  done

  # Validate OpenSpec spec namespaces match `contracts` or REGISTRY.md (G-0006 R8).
  for d in "$arch"/openspec/specs/*/; do
    ns=$(basename "${d%/}")
    if [ "$ns" != contracts ] && [ -z "${prefix_of_slug[$ns]:-}" ]; then
      err "openspec/specs/$ns/: namespace must be 'contracts' or a repo directory in REGISTRY.md (G-0006 R8)"
    fi
  done

  # Parse Scope headers for in-flight changes (G-0006 R8).
  declare -A change_scopes
  for ch in "$arch"/openspec/changes/*/; do
    cid=$(basename "${ch%/}")
    prop="$ch/proposal.md"
    if [ ! -f "$prop" ]; then
      err "openspec/changes/$cid/: missing proposal.md"
      continue
    fi
    raw_scope=$(sed -n 's/^- Scope:[[:space:]]*//p' "$prop" | head -1)
    if [ -z "$raw_scope" ]; then
      err "openspec/changes/$cid/proposal.md: missing '- Scope:' header (G-0006 R8)"
      change_scopes[$cid]="G"
      continue
    fi
    scopes="G"
    IFS=', ' read -r -a tokens <<<"$raw_scope"
    for tok in "${tokens[@]}"; do
      [ -n "$tok" ] || continue
      if [ "$tok" = global ] || [ "$tok" = contracts ]; then
        continue
      elif [ -n "${prefix_of_slug[$tok]:-}" ]; then
        scopes="$scopes ${prefix_of_slug[$tok]}"
      else
        err "openspec/changes/$cid/proposal.md: unknown Scope '$tok' (not in REGISTRY.md)"
      fi
    done
    change_scopes[$cid]="$scopes"
  done

  # Lightweight diagram freshness check: every active repo and contract appears in system-overview.md.
  overview="$arch/architecture/system-overview.md"
  if [ ! -f "$overview" ]; then
    err "architecture/system-overview.md: missing living system overview diagram"
  else
    for p in "${!dir_of[@]}"; do
      [ "$p" = G ] && continue
      [[ ${status_of_prefix[$p]} == active* ]] || continue
      slug=${dir_of[$p]#adr/}
      if ! grep -qw "$slug" "$overview"; then
        err "architecture/system-overview.md: active repo '$slug' from REGISTRY.md is not referenced in the system overview"
      fi
    done
    for cd in "$arch"/openspec/specs/contracts/*/; do
      cname=$(basename "${cd%/}")
      if ! grep -qw "$cname" "$overview"; then
        err "architecture/system-overview.md: contract '$cname' from openspec/specs/contracts/ is not referenced in the system overview"
      fi
    done
  fi
fi

if git -C "$root" rev-parse --git-dir >/dev/null 2>&1; then
  files=$(git -C "$root" ls-files --cached --others --exclude-standard)
else
  files=$(cd "$root" && find . -type f -not -path './.git/*' | sed 's|^\./||')
fi

while IFS= read -r file; do
  [ -f "$root/$file" ] || continue
  # Allowed citing prefixes for this file: always includes G plus any repo scope.
  allowed="G $own"
  in_adr=0
  if [ $is_arch -eq 1 ]; then
    case "$file" in
      adr/*/*)
        d=${file#adr/}; d="adr/${d%%/*}"
        allowed="G ${prefix_of_dir[$d]:-$own}"
        in_adr=1
        ;;
      openspec/specs/contracts/*)
        allowed="G"
        ;;
      openspec/specs/*/*)
        ns=${file#openspec/specs/}; ns=${ns%%/*}
        allowed="G ${prefix_of_slug[$ns]:-$own}"
        ;;
      openspec/changes/*/specs/contracts/*)
        allowed="G"
        ;;
      openspec/changes/*/specs/*/*)
        rest=${file#openspec/changes/*/specs/}; ns=${rest%%/*}
        allowed="G ${prefix_of_slug[$ns]:-$own}"
        ;;
      openspec/changes/*/*)
        cid=${file#openspec/changes/}; cid=${cid%%/*}
        allowed="${change_scopes[$cid]:-G}"
        ;;
    esac
  fi
  while IFS=: read -r line cite; do
    id=${cite%% *}; rule=""; [[ $cite == *" "* ]] && rule=${cite#* }
    p=${id:0:1}; where="$file:$line: $cite"
    if [ -z "${dir_of[$p]:-}" ]; then err "$where: unknown prefix '$p' (not in REGISTRY.md)"; continue; fi
    if [[ " $allowed " != *" $p "* ]]; then
      err "$where: relies on another repo's local ADR; promote the rule to global (G-0006 R3)"
      continue
    fi
    adr=( "$arch/${dir_of[$p]}/$id"-*.md )
    if [ ${#adr[@]} -eq 0 ]; then err "$where: no such ADR"; continue; fi
    s=$(status_of "${adr[0]}")
    if [ $in_adr -eq 0 ] && [ "$s" != accepted ]; then
      case $s in
        superseded) err "$where: $id is superseded by $(strip_discussion "${adr[0]}" | sed -n 's/^- Superseded-by: *//p' | head -1); cite that instead (G-0006 R7)" ;;
        proposed)   err "$where: $id is not decided yet; merge its ADR PR first (G-0006 R6)" ;;
        *)          err "$where: $id was $s; it cannot be cited (G-0006 R7)" ;;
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
