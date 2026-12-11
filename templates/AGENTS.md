# AGENTS.md

## Architecture & docs

This repo follows the shared rules in
`../adr-spec-architecture/agents/shared-rules.md`. Read them first; they are not
repeated here. Keep `../adr-spec-architecture` on `main` (ADRs are append-only); read
contracts at the tag in `.architecture-version`.

| What | Where |
|------|-------|
| This repo's ADRs (prefix `<X>`) | `../adr-spec-architecture/adr/<dir>/`: cite `<X>-NNNN Rn` |
| Global ADRs | `../adr-spec-architecture/adr/global/`: cite `G-NNNN Rn` |
| New ADRs | PR in the architecture repo, **never** in this repo |
| Living specs | `openspec/specs/` |
| In-flight changes | `openspec/changes/` |
| Contracts this repo implements | `<contract path(s)> (<provider\|consumer>)` at the pinned tag |

## Verify

```sh
<repo's build/test/lint command>
../adr-spec-architecture/scripts/check-adr-refs.sh .
```

## Repo-specific notes

<Only facts unique to this repo: build quirks, layout, owners.>
