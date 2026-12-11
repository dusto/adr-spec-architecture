# B-0002: Draft orders live only in the browser until submitted

- Status: accepted
- Date: 2026-12-11
- Supersedes: —
- Superseded-by: —

> Decided in its own PR before the `offline-draft-orders` change was implemented
> (G-0005 R6). B-0003 records the alternative that was rejected.

## Context

Offline drafts need somewhere to live before Orders has seen them. Storing them on a
Storefront server would make Storefront hold order state, against B-0001 R1.

## Decision

- **R1** A draft order exists only in browser storage until it is submitted to
  `POST /v2/orders`; Storefront servers never persist drafts.
- **R2** A draft's `id` and `Idempotency-Key` are both minted when the draft is
  created and never change, so every submission attempt is a replay (G-0002 R3,
  G-0004 R1).

## Consequences

- Drafts do not roam between devices (accepted; see the change's design.md).
- Clearing browser storage discards unsubmitted drafts.
