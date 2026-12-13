# Initiative designs (RFCs)

High-level, **initiative-scoped** system designs that bridge a business initiative (an
Epic or milestone in your issue tracker) and the concrete deliverables (work items +
OpenSpec changes) that implement it.

## When to write an RFC vs. go straight to an OpenSpec change

- **Write an RFC (`rfcs/RFC-NNNN-<slug>.md`)** when an initiative:
  - Spans multiple repositories or teams,
  - Introduces or modifies a cross-repo contract (`openspec/specs/contracts/`),
  - Adds a new service, datastore, or external dependency (changes `architecture/`), or
  - Needs architectural alignment and work-item slicing before individual changes start.
- **Skip `rfcs/`** for straightforward single-repo work with no topology or contract
  impact—create a work item and an `openspec/changes/<name>/` folder directly.

## Lifecycle

```text
draft (PR) ──▶ approved (merged) ──▶ ADR PRs + work items + OpenSpec changes ──▶ implemented (frozen)
          └──▶ abandoned (merged with ## Outcome)
```

1. **Draft & review**: Open a PR in this repository with `templates/rfc.md`. Include the
   target system/flow diagram, affected repos, required ADRs, contract changes, and the
   proposed breakdown of deliverables (work items).
2. **Approve & slice**: Once signed off by architecture owners and affected repo owners
   (CODEOWNERS), merge as `approved`. Create the tracking work items in your issue
   tracker from the RFC's breakdown—each work item maps 1:1 to an
   `openspec/changes/<name>/` folder.
3. **Freeze on completion**: Once all child work items have archived their OpenSpec
   changes and any topology changes have rolled up into `architecture/`, mark the RFC
   `implemented`. **Do not keep editing an implemented RFC**; living truth lives in
   `architecture/`, `adr/`, and `openspec/specs/`.

## Index

| ID | Initiative | Status | Affected repos |
|----|------------|--------|----------------|
| [RFC-0001](RFC-0001-order-status-events.md) | Push order status updates to Storefront | draft | `project1`, `project2` |
