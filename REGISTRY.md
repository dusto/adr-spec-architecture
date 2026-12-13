# Repository & ADR prefix registry

Every repo in the set gets **one uppercase letter**, an ADR directory under `adr/`, and
a living-spec namespace under `openspec/specs/` in this central store (G-0006 R1–R2,
G-0006 R8). Add a row here, the directories, a CODEOWNERS entry, and a node in
`architecture/system-overview.md` in one PR before the repo's first ADR or spec.
Letters and numbers are never reused, even after a repo is archived or an ADR is
rejected.

| Prefix | ADR directory | Repo | Status |
|--------|---------------|------|--------|
| `G` | `adr/global/` | adr-spec-architecture | active: rules binding more than one repo |
| `A` | `adr/project1/` | adr-spec-project1 | active |
| `B` | `adr/project2/` | adr-spec-project2 | active |

<!-- check-adr-refs.sh parses this table: keep the column order. -->
