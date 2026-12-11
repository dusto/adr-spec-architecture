# System overview (living design)

> Living document: edit in place when the system changes; Git history is the record.
> If an edit contradicts an accepted ADR rule, the same PR must add a superseding ADR
> (G-0005 R4).

## Components

```
 ┌──────────────────────┐   Orders API v2 (HTTP/JSON)   ┌──────────────────────┐
 │ project2: Storefront │ ────────────────────────────▶ │ project1: Orders     │
 │ (consumer)           │   design/contracts/           │ (provider, owns      │
 │ ADR prefix B         │   orders-api.md               │  order data) prefix A│
 └──────────────────────┘                               └──────────────────────┘
```

| Component | Owns | Depends on |
|-----------|------|------------|
| Orders (project1) | Order lifecycle and storage; mints order IDs | — |
| Storefront (project2) | Cart, checkout UI; mints draft order IDs | Orders API v2 |

## Cross-cutting rules in force

- Contracts: G-0002 R1–R4
- Identifiers: G-0004 R1–R2

## Open questions

- Should order events be pushed to Storefront (webhook) instead of polled? Not yet
  decided; would become a new contract and likely a new global ADR.
