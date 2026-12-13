# checkout Specification

> Living spec: current checkout behavior in `adr-spec-project2`. Updated by archiving
> OpenSpec changes in this store.

## Purpose

Turn a cart into an order through the Orders API v2 contract
(`openspec/specs/contracts/orders-api/spec.md`).

## Requirements

### Requirement: Submit order
The storefront SHALL create the order with `POST /v2/orders`, sending an
`Idempotency-Key`. (Constrained by: G-0007 R3)

#### Scenario: Successful checkout
- **WHEN** the user confirms a valid cart
- **THEN** the storefront shows the confirmation page with the order `id` returned by Orders

### Requirement: Safe retry on network failure
The storefront SHALL retry a failed submission only with the same `Idempotency-Key`.
(Constrained by: G-0007 R3)

#### Scenario: Timeout then retry
- **WHEN** the first submission times out and the user retries
- **THEN** the retry reuses the key and at most one order is created

### Requirement: Order status display
The storefront SHALL display order status fetched from the Orders API at render time.
(Constrained by: B-0001 R1)

#### Scenario: Orders unavailable
- **WHEN** the Orders API cannot be reached
- **THEN** the page shows "status unavailable" rather than a cached status
