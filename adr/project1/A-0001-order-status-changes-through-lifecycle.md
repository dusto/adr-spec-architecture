# A-0001: Order status changes only through the lifecycle module

- Status: accepted
- Date: 2026-12-11
- Supersedes: —
- Superseded-by: —

## Context

Order status was being written from three places (API handler, payment webhook,
admin script), and invalid transitions (`shipped` → `pending`) reached the database.

## Decision

- **R1** Only the order lifecycle module writes an order's `status`; every other
  caller requests a transition through it.
- **R2** Allowed transitions are exactly: `pending→paid`, `pending→cancelled`,
  `paid→shipped`, `paid→cancelled`. Anything else is rejected.

## Consequences

- One place to audit and test transitions.
- This is local: consumers only see `status` values via the contract (G-0002 R1);
  how Orders enforces them is not their concern.
