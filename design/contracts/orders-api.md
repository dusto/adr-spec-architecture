# Contract: Orders API v2

- Provider: adr-spec-project1 · Consumer(s): adr-spec-project2
- Governing rules: G-0002 R1–R4, G-0004 R1–R2
- Version: `v2` (v1 retired when IDs moved to UUIDv7, see G-0004)

> Living contract. Additive edits only within v2 (G-0002 R2). Merge and tag here
> before either repo implements a change (G-0002 R4).

## `POST /v2/orders`

Creates an order.

| Header | Required | Notes |
|--------|----------|-------|
| `Idempotency-Key` | yes | Replays within 24h return the original response (G-0002 R3). |

Request:

```json
{ "id": "0193b7e2-6c1a-7c3e-9f2a-6f1d2b9e4a10", "lines": [{ "sku": "SKU-1", "qty": 2 }] }
```

`id` is optional; when present it is a client-minted UUIDv7 (G-0004 R1).

Responses: `201` order · `409` key reused with a different body · `422` validation.

## `GET /v2/orders/{id}`

Returns an order:

```json
{ "id": "…", "status": "pending|paid|shipped|cancelled", "lines": [...], "created_at": "RFC 3339 UTC" }
```

Consumers must ignore unknown fields (G-0002 R2).

## Changelog

| Date | Change | Tag |
|------|--------|-----|
| 2026-12-11 | v2 published | v0.1.0 |
