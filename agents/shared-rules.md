# Shared agent rules (all repos)

Every code repo's `AGENTS.md` points here. These rules are written once; do not copy
them into code repos. Paths assume this repo is checked out as
`../adr-spec-architecture` next to the code repo, on `main`.

## Before changing anything

1. Read `../adr-spec-architecture/adr/global/README.md` and
   `../adr-spec-architecture/adr/<repo>/README.md` (the directory for the repo you
   are in is listed in its `AGENTS.md`). Every **accepted** rule is a hard constraint.
   Rejected and withdrawn ADRs explain what was already considered; read them before
   proposing something similar.
2. **Do not burn tokens on ADR discussion archives.** The generated `README.md` index
   already lists every accepted rule inline. When you need an ADR's Context,
   Consequences, or Outcome, read **only the decision body above
   `<!-- adr-discussion:start -->`** (use `../adr-spec-architecture/scripts/read-adr.sh
   <path>` or stop at the marker). Only read `## Discussion archive`
   (`read-adr.sh <path> --with-discussion`) when explicitly researching past debate,
   reopening a rejected/withdrawn ADR, or writing a superseding ADR.
3. If the change touches a cross-repo API, read its contract **at the pinned tag**:
   `git -C ../adr-spec-architecture show $(cat .architecture-version):design/contracts/<file>`.
4. Read the living spec for the capability: `openspec/specs/<capability>/spec.md`.

## Where things go

| You are writing… | Put it in… |
|------------------|------------|
| A permanent rule binding several repos | ADR PR in the architecture repo, `adr/global/` |
| A permanent rule binding this repo | ADR PR in the architecture repo, `adr/<repo>/` |
| How a capability behaves now | `openspec/specs/` via an OpenSpec change, **in the code PR** |
| Mechanism, trade-offs, alternatives | The change's `design.md` |
| Work to be done | Jira (via a human), never a doc in a repo |

**Never create ADR files in a code repo** (G-0005 R1). Most design decisions are
**not** ADRs. Propose one only when the rule would still be enforced after the feature
ships and a future change could break it without knowing.

## Order of work

1. Draft the OpenSpec change in the code repo.
2. For each decision that needs an ADR, open a **separate PR in the architecture
   repo** using `templates/adr.md`, status `proposed`. Tell the human it needs review
   and sign-off. Do not write code that depends on it until it merges as `accepted`.
3. Implement in the code repo, citing only accepted ADRs (G-0005 R7).

## Hard rules

- **Never edit an accepted ADR**, except to set `Status: superseded` and
  `Superseded-by:` when adding its replacement (G-0005 R4).
- **Never contradict an accepted rule silently.** Stop and say so; it needs a
  superseding ADR decided first.
- **Cite rules by ID** (`G-0002 R3`, `<X>-NNNN Rn`). Only accepted ADRs, and only
  global or this repo's own (G-0005 R3, R7).
- **Behavior change ⇒ spec change in the same PR.**
- **Cross-repo contract change ⇒ architecture PR + tag first** (G-0002 R4). Implement
  only contract versions present at the pinned tag.
- When an ADR PR is decided, set its final status, `PR:`, and `Sign-off:` before
  merge. For `rejected` or `withdrawn`, write the `## Outcome`. Archive the PR's
  reviews and comments below `<!-- adr-discussion:start -->` with
  `scripts/archive-pr-comments.sh` (or via the `archive-adr-discussion` workflow),
  then run `scripts/gen-adr-index.sh adr/<dir>`.

## Before you finish

Run the repo's verify command (in its `AGENTS.md`) and
`../adr-spec-architecture/scripts/check-adr-refs.sh .`. Both must pass.

## When reviewing a PR

Flag, as review comments:
- A `design.md` decision that reads like a permanent rule but has no ADR.
- An ADR that is really mechanism (belongs in design/spec).
- Behavior changed without a spec delta.
- A citation of anything but an accepted ADR.
- An ADR file in a code repo.
- An ADR PR being merged without sign-off, final status, or its PR discussion archived.
