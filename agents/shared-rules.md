# Shared agent rules (all repos)

Every code repo's `AGENTS.md` points here. These rules are written once; do not copy
them into code repos. This repository is the central **OpenSpec Store** and architecture
repo (G-0006 R1). Use an OpenSpec Workset (`openspec workset open <name>`) so your
session sees both this store and the target code repo(s), or keep this repo checked out
at `../adr-spec-architecture` on `main`.

## Before changing anything

1. Run `openspec context` (or inspect `openspec/config.yaml`) to confirm your active
   OpenSpec Store root.
2. Read `adr/global/README.md` and `adr/<repo>/README.md` for every repo touched by the
   change. Every **accepted** rule is a hard constraint. Rejected and withdrawn ADRs
   explain what was already considered; read them before proposing something similar.
3. **Do not burn tokens on ADR discussion archives.** The generated `README.md` index
   lists every accepted rule inline. When you need an ADR's Context, Consequences, or
   Outcome, read **only the decision body above `<!-- adr-discussion:start -->`** (use
   `scripts/read-adr.sh <path>` or stop at the marker). Only pass `--with-discussion`
   when explicitly researching past debate, reopening a rejected/withdrawn ADR, or
   writing a superseding ADR.
4. Read `architecture/system-overview.md` (and any relevant flow in
   `architecture/flows/` or parent RFC in `rfcs/`).
5. Read the relevant living specs in `openspec/specs/contracts/` (at the pinned tag in
   `.architecture-version` if the code repo pins one) and `openspec/specs/<repo>/`.

## Where things go

| You are writing… | Put it in… |
|---|---|
| High-level multi-repo initiative / system design before slicing work | RFC PR in this store: `rfcs/RFC-NNNN-<slug>.md` |
| A permanent rule binding several repos | ADR PR in this store: `adr/global/` |
| A permanent rule binding one repo | ADR PR in this store: `adr/<repo>/` |
| Living system topology or cross-repo flow diagrams (C4 L1–L2) | This store: `architecture/` (rolled up on archive) |
| Cross-repo contract or repo capability behavior | This store: `openspec/specs/contracts/` or `openspec/specs/<repo>/` via `openspec/changes/<id>/` |
| Implementation mechanism, trade-offs, execution checklist for one work item | This store: `openspec/changes/<id>/` (`proposal.md`, `design.md`, `tasks.md`) |
| Planning, ownership, status | Issue tracker (1 work item ↔ 1 change folder; never mirror `tasks.md` into sub-tasks) |

**Never create ADR files or local `openspec/specs/` / `openspec/changes/` directories in
a code repo** (G-0006 R1). Most design decisions are **not** ADRs. Propose one only when
the rule would still be enforced after the feature ships and a future change could break
it without knowing.

## Order of work

1. **Multi-repo / contract / topology initiative?** Open an RFC PR (`rfcs/`) first so
   architecture owners align on diagrams, contracts, ADRs, and work-item slices.
2. **Draft the OpenSpec change** in this store (`openspec/changes/<id>/`) with a
   `- Scope:` header in `proposal.md` (G-0006 R8) and an `Architecture diagram impact:`
   line in `design.md`.
3. **Decide ADRs first**: for each permanent rule, open a **separate ADR PR** in this
   store using `templates/adr.md`, status `proposed`. Do not write code that depends on
   it until it merges as `accepted` (G-0006 R6–R7).
4. **Implement in code repo(s)**: merge code PR(s) incrementally, linking the tracking
   work item and open store change PR, citing only accepted ADRs.
5. **Archive & roll up once**: after all code PRs for the work item have merged, run
   `openspec archive <id>` in this store and roll up any `architecture/` diagram updates
   in the same archive PR.

## Hard rules

- **Never edit an accepted ADR**, except to set `Status: superseded` and
  `Superseded-by:` when adding its replacement (G-0006 R4).
- **Never contradict an accepted rule silently.** Stop and say so; it needs a
  superseding ADR decided first.
- **Cite rules by ID** (`G-0007 R3`, `<X>-NNNN Rn`). Only accepted ADRs, and only global
  or the scoped repo's own (G-0006 R3, R7).
- **Behavior change ⇒ OpenSpec delta in the store**, archived once code merges.
- **Topology / datastore / cross-repo contract change ⇒ roll up into `architecture/`**
  in the archive PR.
- **Cross-repo contract change ⇒ store contract spec merged first** (and tagged when
  repos pin `.architecture-version`, G-0007 R4).
- When an ADR PR is decided, set its final status, `PR:`, and `Sign-off:` before merge.
  For `rejected` or `withdrawn`, write `## Outcome`. Archive PR comments below
  `<!-- adr-discussion:start -->` with `scripts/archive-pr-comments.sh` (or
  `archive-adr-discussion.yml`), then run `scripts/gen-adr-index.sh adr/<dir>`.

## Before you finish

Run the repo's verify command (in its `AGENTS.md`), `openspec doctor`, and
`../adr-spec-architecture/scripts/check-adr-refs.sh .` (or `./scripts/check-adr-refs.sh .`
in this store). All must pass.

## When reviewing a PR

Flag, as review comments:
- A `design.md` decision that reads like a permanent rule but has no ADR.
- An ADR that is really implementation mechanism (belongs in `design.md` or spec).
- A code PR changing observable behavior without a linked OpenSpec change in the store.
- A store archive PR touching `openspec/specs/contracts/` or `REGISTRY.md` without
  updating `architecture/` (or confirming no topology change).
- A citation of anything other than an accepted ADR, or a cross-repo local ADR citation.
- An ADR file or local `openspec/specs/` / `openspec/changes/` directory in a code repo.
- An ADR PR merging without sign-off, final status, or archived PR discussion.
