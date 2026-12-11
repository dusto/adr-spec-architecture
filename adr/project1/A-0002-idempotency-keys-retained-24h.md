# A-0002: Idempotency keys are retained for 24 hours in the orders store

- Status: accepted
- Date: 2026-12-11
- Supersedes: —
- Superseded-by: —

## Context

G-0002 R3 requires a provider that accepts `Idempotency-Key` to return the original
response for a replay, but leaves retention to the provider. Keeping keys forever
grows without bound; keeping them in memory loses them on restart.

## Decision

- **R1** Idempotency keys and their original response are stored in the orders
  database, in the same transaction as the order, and retained for 24 hours.
- **R2** A replay with the same key and a different request body returns `409`.

## Consequences

- Narrows G-0002 R3 for this provider; does not contradict it (G-0001 R5).
- The 24h window is part of the contract's documented behavior, so the contract
  doc states it; changing it means a contract PR first (G-0002 R4).
