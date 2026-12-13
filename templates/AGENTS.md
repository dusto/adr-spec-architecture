# AGENTS.md

## Architecture, ADRs & OpenSpec Store

This is a **code repository**. All ADRs, living system diagrams, initiative RFCs,
cross-repo contracts, per-repo living specs, and in-flight OpenSpec changes live in the
central architecture repo (`adr-spec-architecture`), configured as an OpenSpec Store
(G-0006 R1).

Read `../adr-spec-architecture/agents/shared-rules.md` first; shared rules are not
repeated here. Register the store locally (`openspec store register ../adr-spec-architecture`)
and open a multi-repo workspace via `openspec workset` (or keep `../adr-spec-architecture`
checked out next to this repo on `main`).

| What | Where |
|------|-------|
| OpenSpec Store pointer | `openspec/config.yaml` (`store: adr-spec-architecture`, config-only) |
| This repo's ADRs (prefix `<X>`) | `adr-spec-architecture/adr/<dir>/`: cite `<X>-NNNN Rn` |
| Global ADRs | `adr-spec-architecture/adr/global/`: cite `G-NNNN Rn` |
| New ADRs | PR in `adr-spec-architecture`, **never** in this repo |
| Living system diagrams | `adr-spec-architecture/architecture/` |
| Initiative designs (RFCs) | `adr-spec-architecture/rfcs/` |
| Living specs (this repo) | `adr-spec-architecture/openspec/specs/<dir>/` |
| Cross-repo contracts | `adr-spec-architecture/openspec/specs/contracts/<name>/spec.md` (`<provider\|consumer>`) |
| In-flight OpenSpec changes | `adr-spec-architecture/openspec/changes/<id>/` |

## Verify

```sh
<repo's build/test/lint command>
../adr-spec-architecture/scripts/check-adr-refs.sh .
openspec doctor
```

## Repo-specific notes

<Only facts unique to this repo: build quirks, layout, owners.>
