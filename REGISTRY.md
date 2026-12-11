# ADR prefix registry

Every repo that keeps ADRs gets **one uppercase letter**, unique across the whole set,
so an ID like `<X>-NNNN` names exactly one decision anywhere. Add a row here (in its own
PR) before a new repo writes its first ADR. Letters are never reused, even after a
repo is archived.

| Prefix | Repo | ADR directory | Status |
|--------|------|---------------|--------|
| `G` | adr-spec-architecture | `adr/` | active — global rules |
| `A` | adr-spec-project1 | `docs/adr/` | active |
| `B` | adr-spec-project2 | `docs/adr/` | active |

<!-- The check script parses this table: keep the column order. -->
