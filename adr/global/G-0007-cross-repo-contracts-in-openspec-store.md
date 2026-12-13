# G-0007: Cross-repo contracts live as versioned OpenSpec specs in the central store

- Status: accepted
- Date: 2026-12-12
- Supersedes: G-0002
- Superseded-by: —

## Context

G-0002 placed cross-repo HTTP contracts under `design/contracts/`. With this repository
now serving as the central OpenSpec Store (G-0006 R1), keeping cross-repo contracts in a
separate `design/` folder split behavioral specs across two mechanisms. Moving contracts
into `openspec/specs/contracts/` lets contract deltas flow through the same OpenSpec
proposal, review, and archive lifecycle as repo specs while freeing top-level
`architecture/` for system-level topology and flow diagrams.

Rules R2–R4 from G-0002 carry forward with updated contract location.

## Decision

- **R1** Every API or event contract shared across repos has exactly one living OpenSpec
  specification in this store under `openspec/specs/contracts/<name>/spec.md`. Provider
  and consumer both implement against it.
- **R2** Paths carry a major version (`/v1/...`). Within a major version only additive
  changes are allowed: new optional fields, new endpoints. Removing or renaming a field,
  or changing its meaning, requires a new major version.
- **R3** A client never automatically retries a non-idempotent call unless it sends an
  `Idempotency-Key`; a provider that accepts the header returns the original response
  for a replayed key.
- **R4** A contract change merges into this store (and is tagged when repos pin
  `.architecture-version`) before either provider or consumer implements it.

## Consequences

- Cross-repo contract changes use the standard OpenSpec delta and `openspec archive`
  workflow alongside repo capability specs.
- Contract changes remain two-phase when breaking or introducing new endpoints: agree
  and archive the contract spec first, then implement provider and consumer work items.
- Consumers must tolerate unknown fields (follows from R2).
- Because OpenSpec reads the store's local checkout (typically `main`), teams that want
  strict snapshot pinning keep `.architecture-version` in code repos referencing a Git
  tag of this store; teams relying solely on additive-only evolution within a major
  version may track `main` directly.
