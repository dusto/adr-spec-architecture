# G-0001: Two-tier ADRs with per-repo prefixes

- Status: superseded
- Date: 2026-12-11
- Supersedes: —
- Superseded-by: G-0005

> Superseded: local ADRs moved from each code repo into this repo (G-0005). Rules
> R2–R5 carry forward there, renumbered.

## Context

Several repositories make up one system. Some decisions bind all of them (wire
contracts, identifiers, cross-cutting practices); others bind a single codebase.
Keeping every ADR in its own repo hides the global ones from the repos they bind;
keeping every ADR centrally forces unrelated repo-internal choices through a shared
review and separates them from the code they govern. Numbering ADRs per repo
(`0001`, `0002`, …) makes IDs collide the moment one repo cites another's.

## Decision

- **R1** Decisions that bind more than one repo are global ADRs in this repo
  (`adr/G-NNNN-*.md`). Decisions that bind one repo are local ADRs in that repo
  (`docs/adr/<X>-NNNN-*.md`).
- **R2** Every repo with ADRs owns exactly one uppercase prefix letter, recorded in
  `REGISTRY.md` before its first ADR. Prefixes are never reused.
- **R3** A repo may cite global ADRs and its own local ADRs. It may not cite another
  repo's local ADR; a rule that two repos depend on must be promoted to global.
- **R4** An accepted ADR is never edited except to mark it superseded. Changing a
  decision means writing a new ADR that supersedes it.
- **R5** A local ADR may narrow a global rule but never contradict one.

## Consequences

- IDs are globally unique and greppable (`G-0002 R3`), so a CI script can verify every
  citation.
- Promoting a local rule to global is a two-step change: new `G-` ADR here, then a
  local ADR in the owning repo marked `superseded by G-NNNN`.
- Repos must be able to read this repo (checked out next to them in CI and dev).
