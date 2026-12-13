# G-0005: All ADRs live in the architecture repo and are decided before code

- Status: superseded
- Date: 2026-12-11
- Supersedes: G-0001
- Superseded-by: G-0006

## Context

G-0001 put local ADRs in each code repo so a decision could land in the same PR as
its code. In practice that coupling hurt in three ways:

- When a code PR was rejected, its ADR went with it, including the record of a
  decision that was considered and turned down, which is worth keeping.
- A contested decision was argued inside a code review, after the code was written.
- Two open PRs could claim the same local ADR number without either noticing.

ADRs are decisions, made before implementation. Living specs are descriptions of
what the code does now, and must change in the same commit as the code. Only the
specs need to be co-located with code.

## Decision

- **R1** Every ADR lives in this repo: global ones in `adr/global/`, each code repo's
  in `adr/<repo>/`. Code repos contain no ADRs; they keep their living specs.
- **R2** Each `adr/<repo>/` directory has exactly one uppercase prefix letter,
  recorded in `REGISTRY.md` before its first ADR. Prefixes and numbers are never reused.
- **R3** A repo may rely on global ADRs and its own. It may not rely on another
  repo's local ADR; a rule two repos depend on is promoted to global.
- **R4** An accepted ADR is never edited except to mark it superseded. Changing a
  decision means a new ADR that supersedes it.
- **R5** A local ADR may narrow a global rule but never contradict one.
- **R6** An ADR is decided in its own PR, before code depends on it. That PR merges
  whatever the outcome: `accepted`, `rejected`, or `withdrawn`. A rejected or
  withdrawn ADR records why in an `## Outcome` section.
- **R7** Outside `adr/`, only `accepted` ADRs may be cited.

## Consequences

- Rejected and withdrawn decisions are kept permanently and are searchable.
- Promoting a local rule to global is `git mv` plus a new ID, all in one repo.
- Number collisions surface as merge conflicts in one repo; the later PR renumbers
  before merge.
- Every local decision costs a PR in this repo, even an uncontroversial one. Agents
  are expected to open it as part of drafting a change.
- ADRs are append-only, so code repos check citations against this repo's `main`.
  `.architecture-version` still pins the living design and contracts, which do change.
- Each `adr/<repo>/` directory is owned via CODEOWNERS by that repo's team.
