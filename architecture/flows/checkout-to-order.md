# Flow: Checkout to order creation

> Living cross-repo flow (C4 Level 2 sequence). Covers only interactions across
> repository boundaries; repo-internal steps belong in code and ephemeral change
> `design.md` files.

Governing rules: G-0007 R1–R3, G-0004 R1–R2.
Contract spec: [`openspec/specs/contracts/orders-api/spec.md`](../../openspec/specs/contracts/orders-api/spec.md).

```mermaid
sequenceDiagram
    actor Customer
    participant Storefront as project2: Storefront
    participant Orders as project1: Orders

    Customer->>Storefront: Confirm checkout
    Note over Storefront: Mint UUIDv7 id + Idempotency-Key (G-0004 R1)

    loop Initial attempt or safe retry
        Storefront->>Orders: POST /v2/orders (Idempotency-Key, id, lines)
        alt First request
            Orders-->>Storefront: 201 Created (status: pending)
        else Replay within 24h (same key + body)
            Orders-->>Storefront: 201 Original response (G-0007 R3)
        else Key reused with different body
            Orders-->>Storefront: 409 Conflict
        end
    end

    Storefront-->>Customer: Show confirmation with order id

    Customer->>Storefront: View order status
    Storefront->>Orders: GET /v2/orders/{id}
    Orders-->>Storefront: 200 Order (ignore unknown fields, G-0007 R2)
    Storefront-->>Customer: Render live status
```
