# RFC-0001: Push order status updates to Storefront

- Status: draft
- Date: 2026-12-12
- Initiative / Epic: `PLAT-42` (example)
- Affected repos: `project1` (`adr-spec-project1`), `project2` (`adr-spec-project2`)
- Respects: G-0004 R1–R2, G-0006 R1–R8, G-0007 R1–R4

> Example initiative-level system design. Bridges a cross-repo Epic into concrete ADRs,
> contract updates, diagram roll-ups, and 1:1 work-item / OpenSpec change slices.

## Problem & goal

Storefront currently polls `GET /v2/orders/{id}` whenever a user views an order page.
Customers want timely updates when an order transitions to `paid`, `shipped`, or
`cancelled` without aggressive client polling.

## Target system view (C4 L2)

```mermaid
flowchart LR
    project1["project1: Orders\n(Publisher)"]
    bus[("Event / Webhook Delivery")]
    project2["project2: Storefront\n(Subscriber)"]

    project1 -->|"order-events v1\n(order.status_changed)"| bus
    bus -->|"Signed HTTP webhook / event"| project2
```

## Architecture & contract impact

- **Living diagrams (`architecture/`)**: On completion, update
  `architecture/system-overview.md` with the async delivery channel and add
  `architecture/flows/order-status-notifications.md`.
- **Contracts (`openspec/specs/contracts/`)**: Add a new versioned event contract spec
  `openspec/specs/contracts/order-events/spec.md` (`v1`) defining payload shape,
  UUIDv7 event IDs (G-0004 R1), and at-least-once delivery semantics.
- **Orders remains source of truth**: Delivery is advisory (triggers UI refresh / user
  notification) and does not replicate authoritative order state server-side in
  Storefront (Storefront's own OpenSpec change will verify against its local ADRs).

## Permanent rules requiring ADRs before implementation

Open separate ADR PRs in `adr/` before dependent code starts (G-0006 R6):

1. `adr/global/G-NNNN` (proposed): Cross-repo event contracts require versioned event
   schemas, idempotent consumers, and authenticated delivery.
2. `adr/project1/A-NNNN` (proposed): Outbox pattern or transactional emission so status
   changes never emit events for uncommitted transitions.

## Proposed work-item breakdown

Each slice becomes **one** work item in the issue tracker linked 1:1 to **one**
`openspec/changes/<name>/` folder in this store (execution steps stay in each change's
`tasks.md`, not mirrored as sub-tasks):

| Order | Deliverable (Work item) | OpenSpec change ID | Target repo(s) | Depends on |
|-------|-------------------------|--------------------|----------------|------------|
| 1 | Define `order-events` v1 contract spec | `add-order-events-contract` | Store only (`contracts/`) | Global event ADR |
| 2 | Emit `order.status_changed` events on transitions | `orders-emit-status-events` | `project1` | Slice 1 + Orders ADR |
| 3 | Receive events and trigger live storefront notifications | `storefront-status-notifications` | `project2` | Slice 1 |

## Non-goals

- Replacing `GET /v2/orders/{id}` as the authoritative read path.
- Real-time inventory or fulfillment tracking outside order status transitions.
