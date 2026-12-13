# order-creation Specification

> Living spec: current behavior of order creation in `adr-spec-project1`. Updated by
> archiving OpenSpec changes in this store; Git history is its record. Mechanism lives
> in code and ephemeral change `design.md`, rules in ADRs.

## Purpose

Create orders through `POST /v2/orders` as defined by the Orders API v2 contract
(`openspec/specs/contracts/orders-api/spec.md`).

## Requirements

### Requirement: Idempotent creation
The service SHALL require an `Idempotency-Key` on order creation and SHALL return
the original response for a replay within 24 hours. (Constrained by: G-0007 R3, A-0002 R1)

#### Scenario: Replay returns original order
- **WHEN** a client sends `POST /v2/orders` twice with the same key and body
- **THEN** both responses are `201` with the same order `id`
- **AND** exactly one order exists

#### Scenario: Key reused with a different body
- **WHEN** a client reuses a key with a different body
- **THEN** the response is `409` (A-0002 R2)

### Requirement: Client-minted IDs
The service SHALL accept an optional client-supplied `id`, which MUST be a UUIDv7;
otherwise it mints one. (Constrained by: G-0004 R1)

#### Scenario: Invalid client id
- **WHEN** `id` is present but not a UUIDv7
- **THEN** the response is `422`

### Requirement: New orders start pending
The service SHALL create every order with status `pending`. (Constrained by: A-0001 R2)

#### Scenario: Fresh order
- **WHEN** an order is created
- **THEN** `GET /v2/orders/{id}` returns `status: "pending"`
