# orders-api Specification (Contract: Orders API v2)

- Provider: `adr-spec-project1` · Consumer(s): `adr-spec-project2`
- Governing rules: G-0007 R1–R4, G-0004 R1–R2
- Version: `v2` (v1 retired when IDs moved to UUIDv7, see G-0004)

> Living cross-repo behavioral contract spec. Additive edits only within `v2`
> (G-0007 R2). Merge into this store (and tag if repos pin `.architecture-version`)
> before either side implements a change (G-0007 R4). In a real codebase, machine-readable
> wire schemas (`.proto`, OpenAPI, JSON Schema) live in the provider repo or a dedicated
> schema repo and are linked here rather than duplicated.

## Purpose

Define the shared HTTP/JSON contract between the Orders service (`project1`, provider)
and its consumers (`project2`, Storefront) for creating and reading orders.

## Requirements

### Requirement: Create order (`POST /v2/orders`)
The Orders API SHALL expose `POST /v2/orders` to create an order and SHALL require an
`Idempotency-Key` header. Replays within 24 hours SHALL return the original response.
(Constrained by: G-0007 R1, G-0007 R3, G-0004 R1)

Request body:

```json
{ "id": "0193b7e2-6c1a-7c3e-9f2a-6f1d2b9e4a10", "lines": [{ "sku": "SKU-1", "qty": 2 }] }
```

`id` is optional; when present it MUST be a client-minted UUIDv7 (G-0004 R1).

#### Scenario: Successful creation
- **WHEN** a client sends `POST /v2/orders` with a valid `Idempotency-Key` and request body
- **THEN** the service responds `201` with the created order representation

#### Scenario: Idempotent replay
- **WHEN** a client resends `POST /v2/orders` with the same `Idempotency-Key` and body within 24 hours
- **THEN** the service returns the original `201` response without creating a duplicate order (G-0007 R3)

#### Scenario: Key reused with a different body
- **WHEN** a client reuses an `Idempotency-Key` with a different request body
- **THEN** the service responds `409`

#### Scenario: Validation failure
- **WHEN** the request body is invalid (including a non-UUIDv7 `id`)
- **THEN** the service responds `422`

### Requirement: Read order (`GET /v2/orders/{id}`)
The Orders API SHALL expose `GET /v2/orders/{id}` returning the current order state,
and consumers SHALL ignore unknown fields to preserve additive compatibility.
(Constrained by: G-0007 R2, G-0004 R1)

Response body:

```json
{ "id": "…", "status": "pending|paid|shipped|cancelled", "lines": [...], "created_at": "RFC 3339 UTC" }
```

#### Scenario: Existing order fetched
- **WHEN** a consumer calls `GET /v2/orders/{id}` for an existing order
- **THEN** the service returns the current order payload with an RFC 3339 UTC `created_at`
- **AND** consumers tolerate any additive fields introduced within `v2` (G-0007 R2)

## Changelog

| Date | Change | Tag |
|------|--------|-----|
| 2026-12-11 | v2 published | v0.1.0 |
| 2026-12-12 | Migrated from `design/contracts/orders-api.md` into OpenSpec store (G-0007) | — |
