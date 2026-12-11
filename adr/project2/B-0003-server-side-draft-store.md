# B-0003: Store draft orders server-side so they sync across devices

- Status: rejected
- Date: 2026-12-11
- Supersedes: —
- Superseded-by: —

## Context

For offline draft orders, a draft could live on a Storefront server (keyed to the
user) rather than in the browser, so a draft started on a phone could be finished
on a laptop.

## Decision

- **R1** Draft orders are persisted by Storefront servers per user, and synced to
  each device on load.

## Consequences

- Cross-device drafts; Storefront would gain a datastore and become a second holder
  of order state.

## Outcome

Rejected 2026-12-11 in favor of B-0002 (browser-only drafts).

- It contradicts B-0001 R1 (Storefront stores no order state server-side). Adopting
  it would have meant superseding B-0001 as well.
- Cross-device drafts had no user demand. The offline problem is a single device
  losing connectivity for minutes.
- Revisit if cross-device drafts become a product requirement. Start with a new ADR
  that supersedes B-0001.
