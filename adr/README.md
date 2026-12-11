# ADRs

All ADRs for every repo in the set live here (G-0005 R1). Each directory has its own
generated index.

| Directory | Prefix | Scope | Index |
|-----------|--------|-------|-------|
| [`global/`](global/) | `G` | Rules binding more than one repo | [global/README.md](global/README.md) |
| [`project1/`](project1/) | `A` | adr-spec-project1 only | [project1/README.md](project1/README.md) |
| [`project2/`](project2/) | `B` | adr-spec-project2 only | [project2/README.md](project2/README.md) |

Statuses: `proposed` (exists only in an open PR) · `accepted` · `rejected` ·
`withdrawn` · `superseded`. Only `accepted` may be cited outside this directory
(G-0005 R7). Rejected and withdrawn ADRs are kept on purpose: they record what was
considered and why it was not adopted.

## Review, sign-off, and discussion archives

- **PR-first review**: every ADR is decided in its own PR and signed off via
  CODEOWNERS before merge (G-0005 R6). Teams can signal decision state and consensus
  with GitHub labels (`adr:proposed`, `adr:accepted`, `adr:rejected`, `adr:withdrawn`,
  `adr:supersedes`), PR approvals, reactions (`👍`/`👎`/`👀`), or structured vote
  comments (`/accept`, `/reject`, `/withdraw`, `+1`/`-1`). Record `PR:` and
  `Sign-off:` in the ADR header.
- **Full comment capture**: before merging (whatever the outcome), archive all PR
  reviews, conversation comments, inline review comments, labels, and reaction tallies
  at the bottom of the ADR file inside `<!-- adr-discussion:start -->` ..
  `<!-- adr-discussion:end -->` (in a collapsed `<details>` block) using
  `scripts/archive-pr-comments.sh` or `.github/workflows/archive-adr-discussion.yml`.
  See [B-0003](project2/B-0003-server-side-draft-store.md) for an example. <!-- adr-check:ignore -->
- **Token-efficient reading**:
  1. Read the generated `<dir>/README.md` index first — all accepted rules are inline.
  2. When opening an ADR file, read only above `<!-- adr-discussion:start -->` (or run
     `scripts/read-adr.sh <file>`).
  3. Read `## Discussion archive` (`--with-discussion`) only when researching historical
     debate, reopening a rejected/withdrawn ADR, or writing a superseding ADR.
