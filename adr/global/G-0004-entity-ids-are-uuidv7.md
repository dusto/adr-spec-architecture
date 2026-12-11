# G-0004: Entity IDs are UUIDv7 strings

- Status: accepted
- Date: 2026-12-11
- Supersedes: G-0003
- Superseded-by: —

## Context

G-0003's integer IDs exposed order volume to anyone holding two IDs, and Storefront
needed to mint a draft order ID offline before Orders had seen it.

## Decision

- **R1** Entity IDs exposed across repos are UUIDv7, serialized as lowercase
  hyphenated strings.
- **R2** Consumers treat IDs as opaque: no parsing, ordering, or arithmetic on them
  outside the minting repo.

## Consequences

- IDs can be minted by any repo and remain roughly time-ordered for storage.
- `v1` contracts that carried integer IDs moved to `v2` (G-0002 R2).
