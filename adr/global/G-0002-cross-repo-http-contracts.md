# G-0002: Cross-repo calls use versioned, centrally documented HTTP contracts

- Status: superseded
- Date: 2026-12-11
- Supersedes: —
- Superseded-by: G-0007

## Context

project1 (Orders) serves an API that project2 (Storefront) consumes. If the contract
lives only in the provider's repo, the consumer finds out about changes when it breaks;
if each side documents it, the two documents drift.

## Decision

- **R1** Every API called across repos has exactly one contract document, in this repo
  under `design/contracts/`. Provider and consumer both implement against it.
- **R2** Paths carry a major version (`/v1/...`). Within a major version only additive
  changes are allowed: new optional fields, new endpoints. Removing or renaming a field,
  or changing its meaning, requires a new major version.
- **R3** A client never automatically retries a non-idempotent call unless it sends an
  `Idempotency-Key`; a provider that accepts the header returns the original response
  for a replayed key.
- **R4** A contract change merges here, and is tagged, before either side implements it.

## Consequences

- Contract changes are always two-phase: architecture PR → tag → project PRs.
- Consumers must tolerate unknown fields (follows from R2).
