# Proposal: Offline draft orders

- Change ID: `offline-draft-orders` · Work item: `STORE-123` (example)
- Scope: project2
- Parent RFC: — (single-repo change; no cross-repo contract or topology change)
- Respects: G-0007 R3, G-0004 R1–R2, B-0001 R1, B-0002 R1–R2
- Decided first (architecture repo): B-0002 accepted; the server-side alternative rejected <!-- adr-check:ignore -->

## Why

Mobile users lose their checkout when connectivity drops between "confirm" and the
`POST`. They have to rebuild the cart, and some retry blindly and create duplicates.

## What changes

- Confirming checkout while offline saves a **draft** order locally.
- When connectivity returns, the draft is submitted automatically. Every attempt is
  an idempotent replay.
- The confirmation page shows a draft immediately, under its final order `id`.

## Non-goals

- Syncing drafts across devices.
- Offline browsing or cart editing (separate change).
- Any change to the Orders API contract. `v2` already supports client-minted IDs and
  idempotency keys, so no contract update is needed.

## Impact

- Code repo: `adr-spec-project2` (Storefront only).
- Spec: `openspec/specs/project2/checkout/spec.md` (one ADDED, one MODIFIED requirement).
- ADRs were decided first in separate PRs (G-0006 R6).
