# adr-spec-architecture

The **central architecture repo and OpenSpec Store** for a set of projects that span
multiple repositories. It holds every ADR, living system-level architecture diagrams,
initiative RFCs, cross-repo contracts, per-repo living specs, in-flight OpenSpec
changes, the process, and the tooling. Code repos hold their code and a config-only
`openspec/config.yaml` pointer to this store—nothing else from this list.

| Repo | Role in this example | ADR prefix · directory | Spec namespace |
|------|----------------------|------------------------|----------------|
| [adr-spec-architecture](https://github.com/dusto/adr-spec-architecture) | Central OpenSpec Store, all ADRs, living diagrams, RFCs, contracts, process, checks | `G` · `adr/global/` | `openspec/specs/contracts/` |
| [adr-spec-project1](https://github.com/dusto/adr-spec-project1) | *Orders service*: **provides** the Orders API | `A` · `adr/project1/` | `openspec/specs/project1/` |
| [adr-spec-project2](https://github.com/dusto/adr-spec-project2) | *Storefront*: **consumes** the Orders API | `B` · `adr/project2/` | `openspec/specs/project2/` |

The authoritative list is [`REGISTRY.md`](REGISTRY.md).

## The layers: decisions, architecture, specs, and work

| Kind | Written | Lives | Lifespan | Why there |
|------|---------|-------|----------|-----------|
| **Decisions (ADRs)** | **Before** code, in their own PR | Here, `adr/<repo>/` | Append-only | Survive whatever happens to code; rejected ones are kept too |
| **System architecture & diagrams** | Rolled up on topology/contract changes | Here, `architecture/` | Living (C4 L1–L2) | High-level topology & cross-repo flows stay readable without implementation noise |
| **Initiative designs (RFCs)** | Before slicing multi-repo work items | Here, `rfcs/` | Point-in-time (`draft` → `approved` → `implemented`) | Bridges business initiatives to ADRs, contract updates, diagram updates, and work items |
| **Living specs & contracts** | Folded via `openspec archive` | Here, `openspec/specs/` | Living | One OpenSpec Store holds repo capabilities (`<repo>/<capability>/spec.md`) and optional shared behavioral contracts (`contracts/<name>/spec.md`); machine-readable wire schemas (`.proto`, OpenAPI, etc.) stay in code repos |
| **In-flight changes** | Drafted per work item; archived once all code merges | Here, `openspec/changes/<id>/` | Ephemeral | Code repos merge incrementally while one change PR tracks the full spec & checklist |
| **Work tracking** | Any time | Issue tracker (any tool) | Ephemeral | Planning, ownership, and status; links 1:1 to `openspec/changes/<id>/` |

This is G-0006 and G-0007 (superseding G-0005, G-0002, and earlier G-0001 — all kept as examples of superseding). <!-- adr-check:ignore -->

## What goes where

Answer top to bottom; the first "yes" decides.

| # | Question | If yes → |
|---|----------|----------|
| 1 | Is it **planning, prioritization, ownership, or status**? | Issue tracker (Initiative/Epic → Work item) |
| 2 | Is it a **multi-repo initiative, contract change, or topology shift** that needs high-level design before slicing work? | `rfcs/RFC-NNNN-<slug>.md` |
| 3 | Does a change **contradict an accepted ADR rule**? | A new ADR that **supersedes** it, decided **before** code |
| 4 | Is it a **permanent rule a future change could break without knowing**, binding **more than one repo**? | `adr/global/G-NNNN-*.md` |
| 5 | Same, but binding **one repo**? | `adr/<repo>/<X>-NNNN-*.md` |
| 6 | Does it show **system-level topology, boundaries, or cross-repo flows (C4 L1–L2)**? | `architecture/` (living text-based diagrams) |
| 7 | Does it describe **what a repo's capability or a shared cross-repo behavioral contract does, now**? | `openspec/specs/<repo>/<capability>/spec.md` or (optional, for shared/multi-owner behavioral contracts) `openspec/specs/contracts/<name>/spec.md` — link to `.proto`/OpenAPI in code repos rather than duplicating wire schemas |
| 8 | Is it **implementation design or an execution checklist for one work item**? | `openspec/changes/<id>/` (`proposal.md`, `design.md`, `tasks.md`, delta `specs/`) |

### The same topic across layers

| Kind | Example | Where |
|------|---------|-------|
| ADR rule (why, permanent) | "Clients never retry a non-idempotent call without an idempotency key." | `G-0007 R3` |
| Living diagram (topology) | `project2: Storefront ──orders-api v2──▶ project1: Orders` | `architecture/system-overview.md` |
| Living spec / contract (what, now) | "`POST /v2/orders` requires `Idempotency-Key`; replay within 24h returns original response." | `openspec/specs/contracts/orders-api/spec.md` |
| Initiative design (system-level plan) | "Push order status updates to Storefront" → ADRs + contract + 3 work items | `rfcs/RFC-0001-order-status-events.md` |
| Work item (coordination) | "Offline draft orders" → links 1:1 to `openspec/changes/offline-draft-orders/` | Issue tracker |

## OpenSpec Multi-Repo (Beta): Stores & Worksets

This repo is configured as an **OpenSpec Store** (`.openspec-store/store.yaml` +
`openspec/config.yaml`). Each code repo holds a config-only `openspec/config.yaml` with
`store: adr-spec-architecture`, so OpenSpec commands run inside any code repo target
this store automatically.

> OpenSpec Stores and Worksets are currently in **beta**—CLI flags and metadata fields
> may evolve between minor releases. OpenSpec does not auto-clone or auto-sync stores;
> treat this repo like any Git repository (`git pull`, branch, PR, merge).

One-time developer setup:

```sh
git clone https://github.com/dusto/adr-spec-architecture.git ~/work/adr-spec-architecture
openspec store register ~/work/adr-spec-architecture

# Optional: compose a local multi-repo editor workspace (store + code repos)
openspec workset create orders-platform \
  --member ~/work/adr-spec-architecture \
  --member ~/work/adr-spec-project1 \
  --member ~/work/adr-spec-project2

openspec workset open orders-platform
openspec doctor
```

## ADR lifecycle

```
 open ADR PR ──▶ review & sign-off ──▶ archive PR comments ──▶ merge with FINAL status
  (proposed)      (CODEOWNERS +          (below sentinel,        ├─ accepted   → code may cite it
                   labels / votes)        in <details>)          ├─ rejected   → kept + ## Outcome
                                                                 └─ withdrawn  → kept + ## Outcome
 accepted ──(a later ADR replaces it)──▶ superseded
```

| Status | Citable outside `adr/`? | Example |
|--------|-------------------------|---------|
| `accepted` | yes | G-0006, G-0007, B-0002 <!-- adr-check:ignore --> |
| `rejected` | no | B-0003: server-side drafts, rejected in favour of B-0002 <!-- adr-check:ignore --> |
| `withdrawn` | no | A-0003: archiving, dropped before a decision <!-- adr-check:ignore --> |
| `superseded` | no; cite the successor | G-0001 → G-0005 → G-0006; G-0002 → G-0007; G-0003 → G-0004 <!-- adr-check:ignore --> |
| `proposed` | no; exists only in an open PR | — |

- **Review & sign-off**: ADRs, RFCs, living diagrams, and contract specs are reviewed as
  PRs with CODEOWNERS sign-off (see [`PROCESS.md`](PROCESS.md)).
- **Discussion archives without token bloat**: before an ADR PR merges, its reviews and
  comments are archived at the bottom of the ADR inside
  `<!-- adr-discussion:start -->` .. `<!-- adr-discussion:end -->` via
  `scripts/archive-pr-comments.sh` (or `.github/workflows/archive-adr-discussion.yml`).
  Agents read the generated `adr/<dir>/README.md` index first, or `scripts/read-adr.sh`
  for the decision body only.

Rules: [G-0006](adr/global/G-0006-centralized-openspec-store-and-adrs.md),
[G-0007](adr/global/G-0007-cross-repo-contracts-in-openspec-store.md).

## Citing ADRs

- Cite as `<PREFIX>-<NNNN> R<n>`, e.g. `G-0007 R3` (global) or `<X>-0001 R1` (local).
- A repo and its specs rely on global ADRs and their own only (G-0006 R3). If two repos
  depend on a rule, promote it to `adr/global/`.

## Versioning

- **ADRs: read from `main`.** They are append-only (G-0006 R4), so the latest is always
  safe to check against, and a supersession shows up immediately in every repo's CI.
- **Cross-repo contracts:** live in `openspec/specs/contracts/` on `main` (additive-only
  within a major version, G-0007 R2). Code repos may additionally pin a release tag in
  `.architecture-version` when strict snapshot pinning is desired (G-0007 R4).

## Layout

```
.openspec-store/
  store.yaml            OpenSpec Store identity (version, id, remote)
adr/
  README.md             directory overview & review/archive conventions
  global/   G-…         + generated README.md index
  project1/ A-…         + generated README.md index
  project2/ B-…         + generated README.md index
architecture/
  README.md             zoom boundary, diagram format & roll-up rules
  system-overview.md    living C4 L1–L2 topology diagram (Mermaid)
  flows/                living cross-repo flows
rfcs/
  README.md             initiative-level design lifecycle
  RFC-NNNN-*.md         high-level designs that slice into work items
openspec/
  config.yaml                       OpenSpec Store schema, shared context & artifact rules
  specs/
    contracts/                      optional: shared/multi-owner behavioral contracts (G-0007 R1)
      orders-api/spec.md            (wire schemas like .proto / OpenAPI stay in code repos)
    project1/                       adr-spec-project1 living specs (G-0006 R8)
      order-creation/spec.md
    project2/                       adr-spec-project2 living specs (G-0006 R8)
      checkout/spec.md
  changes/                          in-flight OpenSpec changes (1 folder per work item)
    <change-id>/
      proposal.md                   scope, context, ADR citations
      design.md                     optional implementation design + diagram impact
      tasks.md                      authoritative execution checklist
      specs/<repo>/<capability>/spec.md
agents/                 shared-rules.md: agent instructions, written once
templates/              adr.md, rfc.md, spec.md, work-item.md, AGENTS.md
scripts/                gen-adr-index.sh, check-adr-refs.sh, read-adr.sh, archive-pr-comments.sh
REGISTRY.md             prefix ↔ directory ↔ repo
PROCESS.md              the end-to-end flow
.github/CODEOWNERS      per-repo ownership across adr/, architecture/, rfcs/, openspec/
.github/workflows/      check.yml, archive-adr-discussion.yml
```

## Ownership

Each `adr/<repo>/` and `openspec/specs/<repo>/` is owned (CODEOWNERS) by its repo's
team; `adr/global/`, `architecture/`, `rfcs/`, and `openspec/specs/contracts/` by the
architecture owners (plus affected provider/consumer teams for contracts). Without an
owner, this repo is the first thing to rot.
