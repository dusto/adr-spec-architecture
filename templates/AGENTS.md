# AGENTS.md

## Architecture & docs

This repo follows the shared rules in
`../adr-spec-architecture/agents/shared-rules.md`. Read them first; they are not
repeated here. CI checks out the architecture repo at the tag in
`.architecture-version`; locally, keep `../adr-spec-architecture` at that tag.

| What | Where |
|------|-------|
| This repo's ADR prefix | `<X>` (see architecture `REGISTRY.md`) |
| Global ADRs | `../adr-spec-architecture/adr/` — cite `G-NNNN Rn` |
| Local ADRs | `docs/adr/` — cite `<X>-NNNN Rn` |
| Living specs | `openspec/specs/` |
| In-flight changes | `openspec/changes/` |
| Contracts this repo implements | `<contract path(s)> (<provider|consumer>)` |

## Verify

```sh
<repo's build/test/lint command>
../adr-spec-architecture/scripts/check-adr-refs.sh .
```

## Repo-specific notes

<Only facts unique to this repo: build quirks, layout, owners.>
