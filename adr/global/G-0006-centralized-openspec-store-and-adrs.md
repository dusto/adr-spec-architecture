# G-0006: All ADRs and OpenSpec artifacts live in the central architecture store

- Status: accepted
- Date: 2026-12-12
- Supersedes: G-0005
- Superseded-by: —

## Context

G-0005 centralized all ADRs in this repository while leaving living specs and in-flight
OpenSpec changes inside each code repository. For changes that span multiple repos,
splitting specs across repos meant coordinating separate spec PRs and reading multiple
repositories to understand the system as a whole.

OpenSpec's multi-repo **Store** model (`.openspec-store/store.yaml` plus config-only
`openspec/config.yaml` pointers in code repos) lets this repository act as the single
OpenSpec Store alongside ADRs, system-level architecture diagrams, and initiative RFCs.
Code repositories can merge multiple incremental code PRs while a single OpenSpec change
PR in this store stays open until all affected code has landed, then archives once.

Rules R2–R7 from G-0005 carry forward unchanged.

## Decision

- **R1** Every ADR, living spec, and in-flight OpenSpec change lives in this central
  architecture repository (configured as an OpenSpec Store). Code repos contain no ADRs
  and no local `openspec/specs/` or `openspec/changes/` directories; each code repo
  keeps only a config-only `openspec/config.yaml` pointing to this store.
- **R2** Each `adr/<repo>/` directory has exactly one uppercase prefix letter,
  recorded in `REGISTRY.md` before its first ADR. Prefixes and numbers are never reused.
- **R3** A repo (and its specs) may rely on global ADRs and its own. It may not rely on
  another repo's local ADR; a rule two repos depend on is promoted to global.
- **R4** An accepted ADR is never edited except to mark it superseded. Changing a
  decision means a new ADR that supersedes it.
- **R5** A local ADR may narrow a global rule but never contradict one.
- **R6** An ADR is decided in its own PR, before code depends on it. That PR merges
  whatever the outcome: `accepted`, `rejected`, or `withdrawn`. A rejected or
  withdrawn ADR records why in an `## Outcome` section.
- **R7** Outside `adr/`, only `accepted` ADRs may be cited.
- **R8** Living specs in `openspec/specs/` are namespaced under `contracts/` (global) or
  `<repo>/` (matching `REGISTRY.md`), and every in-flight `openspec/changes/<id>/`
  declares its `Scope:` in `proposal.md` so ADR scope checks remain enforceable.

## Consequences

- One repository holds the entire non-code picture: ADRs, living system diagrams,
  initiative RFCs, cross-repo contracts, per-repo specs, and active changes.
- Multi-repo deliverables can merge code incrementally across repos while archiving all
  affected specs and diagram roll-ups in a single store PR.
- Code repos no longer carry spec updates in the same commit as code. Preventing drift
  relies on linking code PRs to their store change PR and closing work items only after
  `openspec archive` merges in this store.
- Developers and agents register this repo locally as an OpenSpec Store and pair it with
  target code repos via OpenSpec Worksets (or sibling checkouts).
- Each `adr/<repo>/` and `openspec/specs/<repo>/` directory is owned via CODEOWNERS by
  that repo's team.
