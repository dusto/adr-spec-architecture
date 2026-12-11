# B-0001: The Orders API is the only source of truth for order state

- Status: accepted
- Date: 2026-12-11
- Supersedes: —
- Superseded-by: —

## Context

Storefront cached order status to render the account page quickly, and users saw
`pending` for orders that had shipped.

## Decision

- **R1** Storefront stores no order state server-side. Order data shown to users is
  read from the Orders API (contract per G-0002 R1) at render time.
- **R2** Any client-side cache of an order is labelled with its fetch time and is
  never used to decide an action (pay, cancel).

## Consequences

- Account pages depend on Orders availability; degrade to a "status unavailable"
  message rather than stale data.
