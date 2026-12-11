# adr-spec-architecture

The **central architecture repo** for a set of projects that span multiple
repositories. It holds everything that binds more than one repo, plus the process
every repo follows. Each project repo holds only what binds itself.

| Repo | Role in this example | ADR prefix |
|------|----------------------|------------|
| [adr-spec-architecture](https://github.com/dusto/adr-spec-architecture) | Global rules, cross-repo design & contracts, process, templates, checks | `G` |
| [adr-spec-project1](https://github.com/dusto/adr-spec-project1) | *Orders service* — **provides** the Orders API | `A` |
| [adr-spec-project2](https://github.com/dusto/adr-spec-project2) | *Storefront* — **consumes** the Orders API | `B` |

The authoritative prefix list is [`REGISTRY.md`](REGISTRY.md).

## What goes where

Answer top to bottom; the first "yes" decides.

| # | Question | If yes → | Lives in |
|---|----------|----------|----------|
| 1 | Is it **work to be done**? | Jira Story / Sub-task | Jira (ephemeral) |
| 2 | Does a change **contradict an accepted ADR rule**? | A new ADR that **supersedes** it, in the same PR | Same place as the ADR it supersedes |
| 3 | Is it a **rule a future change could break without knowing**, and does it bind **more than one repo**? | Global ADR | `architecture/adr/G-NNNN-*.md` |
| 4 | Same, but it binds **only one repo**? | Local ADR | `<repo>/docs/adr/<X>-NNNN-*.md` |
| 5 | Does it describe **how repos talk to each other / the system as a whole, as it is now**? | Living design or contract | `architecture/design/` |
| 6 | Does it describe **what one repo's capability does, as it is now**? | Living spec | `<repo>/openspec/specs/<capability>/spec.md` |

### The same topic, three layers

| Kind | Example | Where |
|------|---------|-------|
| ADR rule (why, permanent) | "Clients never retry a non-idempotent call without an idempotency key." | `G-0002 R3` |
| Spec / design (what & how, now) | "`POST /v1/orders` accepts `Idempotency-Key`; a replay within 24h returns the original response." | `design/contracts/orders-api.md` |
| Ticket (work) | "Add idempotency-key support to order creation." | Jira |

## Lifespans

| Artifact | Lifespan | Changes by |
|----------|----------|------------|
| ADR (global or local) | Permanent | **Never edited** once accepted (typos aside). Superseded by a new ADR. |
| Living design / contract / spec | Permanent | Edited in place; Git history is the design history. |
| OpenSpec change (`openspec/changes/<id>/`) | One PR cycle | Drafted, reviewed in the PR, then `openspec archive` merges its delta into the living spec. |
| Jira Story / Sub-tasks | Until Done | Story **links** to the spec/design PR; sub-tasks are self-contained slices. |
| Tests | Permanent | Enforce the spec. |

## Citing ADRs

- Cite as `<PREFIX>-<NNNN> R<n>`, e.g. `G-0002 R3` (global) or `<X>-0001 R1` (local, where `<X>` is the repo prefix).
- A repo may cite **global** (`G`) ADRs and **its own** local ADRs only. Citing another
  project's local ADR is an error: if a rule binds two repos, promote it to a global ADR.
- A local ADR may narrow a global rule; it may never contradict one. Contradiction means
  superseding the global ADR here first.

## Layout

```
adr/            global ADRs + generated index (adr/README.md)
design/         cross-repo living design and contracts
agents/         shared-rules.md — the agent instructions, written once
templates/      adr.md, spec.md, story.md, subtask.md, AGENTS.md
scripts/        gen-adr-index.sh, check-adr-refs.sh (used by every repo's CI)
REGISTRY.md     ADR prefix per repo
PROCESS.md      the end-to-end flow
```

## Versioning

Project repos pin this repo by tag in a `.architecture-version` file. Their CI checks
out that tag, so a later edit here never silently changes what an older PR was
validated against. Bump the pin deliberately, in its own PR.

## Ownership

This repo needs an owner (a person or a rotation) who merges global ADRs, cuts tags,
and prunes stale design. Without one, this is the first thing to rot.
