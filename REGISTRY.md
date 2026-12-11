# ADR prefix registry

Every repo in the set gets **one uppercase letter** and a directory under `adr/` in
this repo, where all its ADRs live (G-0005 R1–R2). Add a row here, a directory, and a
CODEOWNERS entry in one PR, before the repo's first ADR. Letters and numbers are never
reused, even after a repo is archived or an ADR is rejected.

| Prefix | ADR directory | Repo | Status |
|--------|---------------|------|--------|
| `G` | `adr/global/` | adr-spec-architecture | active: rules binding more than one repo |
| `A` | `adr/project1/` | adr-spec-project1 | active |
| `B` | `adr/project2/` | adr-spec-project2 | active |

<!-- check-adr-refs.sh parses this table: keep the column order. -->
