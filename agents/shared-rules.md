# Shared agent rules (all repos)

Every project repo's `AGENTS.md` points here. These rules are written once; do not
copy them into project repos. Paths below assume this repo is checked out as
`../adr-spec-architecture` next to the project repo.

## Before changing anything

1. Read `../adr-spec-architecture/adr/README.md` (global rules) and this repo's
   `docs/adr/README.md` (local rules). Treat every accepted rule as a hard constraint.
2. If the change touches a cross-repo API, read its contract in
   `../adr-spec-architecture/design/contracts/`.
3. Read the living spec for the capability you are changing:
   `openspec/specs/<capability>/spec.md`.

## Classifying what you write

Use the decision table in `../adr-spec-architecture/README.md#what-goes-where`.
In short:

| You are writing… | Put it in… |
|------------------|------------|
| A permanent rule binding several repos | Propose a global ADR (architecture repo PR) — **do not** write it locally |
| A permanent rule binding this repo only | `docs/adr/<PREFIX>-NNNN-*.md` (prefix in `AGENTS.md`) |
| How a capability behaves now | `openspec/specs/<capability>/spec.md` via an OpenSpec change |
| Mechanism, trade-offs, alternatives | The change's `design.md` |
| Work to be done | Jira (via a human), never a doc in the repo |

Most design decisions are **not** ADRs. Propose an ADR only when the rule would still
be enforced after the feature ships and a future change could break it unknowingly.

## Hard rules

- **Never edit an accepted ADR**, except to set `Status: superseded` and
  `Superseded-by:` when adding its replacement (G-0001 R4).
- **Never contradict an accepted rule silently.** If your change needs to, stop and
  say so; the change needs a superseding ADR (global → architecture repo first).
- **Cite rules by ID** (`G-0002 R3`, `<X>-NNNN Rn`). Never cite another project's local
  ADR (G-0001 R3).
- **Behavior change ⇒ spec change in the same PR.** If code changes what a capability
  does, the OpenSpec delta (or archived spec) changes too.
- **Cross-repo contract change ⇒ architecture PR first** (G-0002 R4). In a project
  repo, only implement contract versions that exist at the pinned tag in
  `.architecture-version`.
- New ADR? Run `../adr-spec-architecture/scripts/gen-adr-index.sh docs/adr` to
  regenerate the index; do not hand-edit it.

## Before you finish

Run the repo's verify command (in its `AGENTS.md`) and
`../adr-spec-architecture/scripts/check-adr-refs.sh .`. Both must pass.

## When reviewing a PR

Flag, as review comments:
- A `design.md` decision that reads like a permanent rule but has no ADR.
- An ADR that is really mechanism (belongs in design/spec).
- Behavior changed without a spec delta.
- A citation to a superseded rule.
