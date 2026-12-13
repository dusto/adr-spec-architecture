## ADDED Requirements

### Requirement: Offline draft orders
The storefront SHALL save a confirmed checkout as a local draft when offline, and
SHALL submit it when connectivity returns. (Constrained by: B-0002 R1, B-0002 R2)

#### Scenario: Confirm while offline
- **WHEN** the user confirms checkout with no connectivity
- **THEN** a draft is stored in the browser and the confirmation page shows its
  final order `id` with a "pending submission" badge

#### Scenario: Reconnect
- **WHEN** connectivity returns
- **THEN** the draft is submitted with its original `id` and `Idempotency-Key`
- **AND** the badge clears after a `201`

#### Scenario: Many attempts, one order
- **WHEN** submission is attempted several times (timeouts, reloads)
- **THEN** at most one order exists in Orders (G-0007 R3)

## MODIFIED Requirements

### Requirement: Safe retry on network failure
The storefront SHALL retry a failed submission, manual or automatic, only with the
same `Idempotency-Key` and the same client-minted order `id`. (Constrained by:
G-0007 R3, B-0002 R2)
