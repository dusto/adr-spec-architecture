# System overview (living architecture)

> Living document (C4 Level 1–2): edit in place when system topology, datastores, or
> cross-repo contracts change. Roll up topology changes from `rfcs/` and
> `openspec/changes/<id>/design.md` in the store archive PR. If an edit contradicts an
> accepted ADR rule, decide a superseding ADR first (G-0006 R4, G-0006 R6).

## System topology

```mermaid
flowchart LR
    user(["Customer (Browser)"])
    project2["project2: Storefront\n(Consumer · ADR prefix B)"]
    project1["project1: Orders\n(Provider · ADR prefix A)"]
    orders_db[("Orders DB\n(Orders & Idempotency Keys)")]

    user -->|"Cart & checkout UI"| project2
    project2 -->|"orders-api (HTTP/JSON v2)\nPOST /v2/orders, GET /v2/orders/{id}"| project1
    project1 -->|"Persists orders & 24h keys"| orders_db
```

## Components & ownership

| Component | Repo | Owns | Depends on | Contract spec |
|-----------|------|------|------------|---------------|
| Orders (`project1`) | `adr-spec-project1` | Order lifecycle, storage, idempotency keys | — | [`orders-api`](../openspec/specs/contracts/orders-api/spec.md) (provider) |
| Storefront (`project2`) | `adr-spec-project2` | Cart, checkout UI, browser-local drafts | Orders API v2 | [`orders-api`](../openspec/specs/contracts/orders-api/spec.md) (consumer) |

## Cross-repo flows

- [Checkout to order creation](flows/checkout-to-order.md)

## Cross-cutting rules in force

- Store & ADRs: G-0006 R1–R8
- Contracts: G-0007 R1–R4
- Identifiers: G-0004 R1–R2

## Open architectural questions

- Should order status updates be pushed to Storefront (events/webhooks) instead of
  polled? Explored in [`rfcs/RFC-0001-order-status-events.md`](../rfcs/RFC-0001-order-status-events.md)
  (currently `draft`).
