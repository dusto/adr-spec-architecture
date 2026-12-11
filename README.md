# adr-spec-architecture

The **central architecture repo** for a set of projects that span multiple
repositories. It holds **every ADR** for every repo, the cross-repo design and
contracts, the process, and the tooling. Code repos hold their code and their
**living specs**, and nothing else from this list.

| Repo | Role in this example | ADR prefix · directory |
|------|----------------------|------------------------|
| [adr-spec-architecture](https://github.com/dusto/adr-spec-architecture) | All ADRs, cross-repo design & contracts, process, templates, checks | `G` · `adr/global/` |
| [adr-spec-project1](https://github.com/dusto/adr-spec-project1) | *Orders service*: **provides** the Orders API | `A` · `adr/project1/` |
| [adr-spec-project2](https://github.com/dusto/adr-spec-project2) | *Storefront*: **consumes** the Orders API | `B` · `adr/project2/` |

The authoritative list is [`REGISTRY.md`](REGISTRY.md).

## The split: decisions vs descriptions

| Kind | Written | Lives | Why there |
|------|---------|-------|-----------|
| **Decisions** (ADRs) | **Before** the code, in their own PR | Here, `adr/<repo>/` | Survive whatever happens to the code; rejected ones are kept too |
| **Cross-repo descriptions** (design, contracts) | Before the code that implements them | Here, `design/` | Several repos implement them |
| **Repo descriptions** (living specs) | **In the same PR** as the code | Code repo, `openspec/specs/` | Must never disagree with the code |
| **Work** | Any time | Jira | Ephemeral |

This is G-0005, which superseded G-0001 (ADRs in each code repo). Both are kept, as <!-- adr-check:ignore -->
an example of superseding.

## What goes where

Answer top to bottom; the first "yes" decides.

| # | Question | If yes → |
|---|----------|----------|
| 1 | Is it **work to be done**? | Jira Story / Sub-task |
| 2 | Does a change **contradict an accepted ADR rule**? | A new ADR that **supersedes** it, decided **before** the change |
| 3 | Is it a **rule a future change could break without knowing**, binding **more than one repo**? | `adr/global/G-NNNN-*.md` |
| 4 | Same, but binding **one repo**? | `adr/<repo>/<X>-NNNN-*.md` |
| 5 | Does it describe **how repos talk / the whole system, now**? | `design/` (living, here) |
| 6 | Does it describe **what one repo's capability does, now**? | `<repo>/openspec/specs/<capability>/spec.md` |

### The same topic, three layers

| Kind | Example | Where |
|------|---------|-------|
| ADR rule (why, permanent) | "Clients never retry a non-idempotent call without an idempotency key." | `G-0002 R3` |
| Contract / spec (what & how, now) | "`POST /v2/orders` requires `Idempotency-Key`; a replay within 24h returns the original response." | `design/contracts/orders-api.md` |
| Ticket (work) | "Add offline draft orders." | Jira |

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
| `accepted` | yes | G-0005, B-0002 <!-- adr-check:ignore --> |
| `rejected` | no | B-0003: server-side drafts, rejected in favour of B-0002 <!-- adr-check:ignore --> |
| `withdrawn` | no | A-0003: archiving, dropped before a decision <!-- adr-check:ignore --> |
| `superseded` | no; cite the successor | G-0001 → G-0005; G-0003 → G-0004 <!-- adr-check:ignore --> |
| `proposed` | no; exists only in an open PR | — |

- **Review & sign-off**: ADRs and cross-repo `design/` PRs are reviewed as PRs with
  CODEOWNERS sign-off. Teams can track outcomes and consensus on GitHub with `adr:*`
  labels, PR approvals, reactions, or structured vote comments (see [`PROCESS.md`](PROCESS.md)).
- **Discussion archives without token bloat**: before an ADR PR merges, its reviews
  and comments are archived at the bottom of the ADR inside
  `<!-- adr-discussion:start -->` .. `<!-- adr-discussion:end -->` via
  `scripts/archive-pr-comments.sh` (or `.github/workflows/archive-adr-discussion.yml`).
  Agents read the generated `adr/<dir>/README.md` index first, or `scripts/read-adr.sh`
  for the decision body only, so long comment chains do not waste context tokens.

Rules: [G-0005](adr/global/G-0005-all-adrs-live-centrally-decided-first.md).

## Citing ADRs

- Cite as `<PREFIX>-<NNNN> R<n>`, e.g. `G-0002 R3` (global) or `<X>-0001 R1` (local).
- A repo relies on global ADRs and its own only (G-0005 R3). If two repos depend on a
  rule, promote it to `adr/global/`.

## Versioning

- **ADRs: read from `main`.** They are append-only (G-0005 R4), so the latest is
  always safe to check against, and a supersession shows up immediately in every
  repo's CI.
- **Design and contracts: pinned.** Code repos pin a tag in `.architecture-version`
  and implement the contract as of that tag. Bump the pin deliberately, in its own PR.

## Layout

```
adr/
  README.md           directory overview & review/archive conventions
  global/  G-…        + generated README.md index
  project1/ A-…       + generated README.md index
  project2/ B-…       + generated README.md index
design/               cross-repo living design and contracts (pinned by tag)
agents/               shared-rules.md: agent instructions, written once
templates/            adr.md, spec.md, story.md, subtask.md, AGENTS.md
scripts/              gen-adr-index.sh, check-adr-refs.sh, read-adr.sh, archive-pr-comments.sh
REGISTRY.md           prefix ↔ directory ↔ repo
PROCESS.md            the end-to-end flow
.github/CODEOWNERS    each adr/<repo>/ and design/ approved by its owners
.github/workflows/    check.yml, archive-adr-discussion.yml
```

## Ownership

Each `adr/<repo>/` is owned (CODEOWNERS) by its repo's team; `adr/global/` and
`design/` by the architecture owners (and affected provider/consumer teams for
contracts), who also sign off on cross-repo PRs, cut tags, and prune stale design.
Without an owner, this repo is the first thing to rot.
