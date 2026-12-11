# A-0003: Move cancelled orders to cold storage after 90 days

- Status: withdrawn
- Date: 2026-12-11
- Supersedes: —
- Superseded-by: —

## Context

The orders table was projected to grow past its storage budget. Most rows past
90 days are cancelled orders that are never read.

## Decision

- **R1** Cancelled orders older than 90 days are moved to cold storage and are no
  longer returned by `GET /v2/orders/{id}`.

## Consequences

- `GET` would return `404` for old cancelled orders, a behavior change visible to
  consumers that would need a contract update.

## Outcome

Withdrawn 2026-12-11 before a decision was reached. A storage upgrade removed the
growth pressure, so the feature was dropped. The decision itself was not judged.
If it returns, note that the `404` behavior is a contract change (G-0002 R2,
G-0002 R4) and needs an architecture PR first.
