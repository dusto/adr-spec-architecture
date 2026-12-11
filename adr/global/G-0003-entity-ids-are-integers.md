# G-0003: Entity IDs are 64-bit integers

- Status: superseded
- Date: 2026-12-11
- Supersedes: —
- Superseded-by: G-0004

> Kept to show what supersession looks like. Do not cite; cite G-0004.

## Context

Orders needed identifiers; the database offered auto-increment keys.

## Decision

- **R1** Entity IDs exposed across repos are 64-bit auto-increment integers.

## Consequences

- Simple and compact, but IDs leak volume and can only be minted by the database.
