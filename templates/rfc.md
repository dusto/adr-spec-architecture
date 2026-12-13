# RFC-NNNN: <Initiative title>

- Status: draft | approved | implemented | abandoned
- Date: YYYY-MM-DD
- Initiative / Epic: <issue tracker ID or link>
- Affected repos: `<repo1>`, `<repo2>`
- Respects: <accepted global ADR rule IDs, e.g. G-0004 R1, G-0006 R1, G-0007 R1>

<!--
High-level system design for multi-repo initiatives, contract changes, or topology
updates. Reviewed and merged as `approved` before slicing work items. Once all child
work items ship and `architecture/` diagrams roll up, mark `implemented` and freeze.
-->

## Problem & goal

<1–3 short paragraphs: business/system problem and desired outcome.>

## Target system view (C4 L1–L2)

```mermaid
flowchart LR
    %% Keep at container/repo/datastore/contract level (no internal classes/files)
```

## Architecture & contract impact

- **Living diagrams (`architecture/`)**: <which diagrams/flows will be updated on completion, or "none">
- **Contracts (`openspec/specs/contracts/`)**: <new or updated contract specs, or "none">

## Permanent rules requiring ADRs before implementation

- <Proposed `G-NNNN` or `<X>-NNNN` decisions to open as separate ADR PRs before code, or "none">

## Proposed work-item breakdown

Each row becomes **one** work item in the issue tracker linked 1:1 to **one**
`openspec/changes/<name>/` folder (do not mirror `tasks.md` into sub-tasks):

| Order | Deliverable (Work item) | OpenSpec change ID | Target repo(s) | Depends on |
|-------|-------------------------|--------------------|----------------|------------|
| 1 | <deliverable> | `<change-id>` | `<repo(s)>` | — |

## Non-goals

- <Explicit exclusions>

## Outcome

<!-- Required only if abandoned; delete otherwise. -->
<Abandoned YYYY-MM-DD. Why. What would reopen it.>
