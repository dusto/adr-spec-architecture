# Process: from idea to merged change

```
 1. Draft          2. Decide             3. Review & merge         4. Work
 ───────────      ─────────────         ──────────────────        ─────────────
 openspec/changes  new rule? → ADR       PR: change + ADR +        Jira Story links PR;
 <id>/ proposal,   (global or local)     spec delta reviewed       sub-tasks carry files,
 design, tasks,    in the SAME PR        together; on merge        contract, ADR rule IDs,
 spec deltas                             `openspec archive`        verify command
```

## 1. Draft (any model, ideally a frontier one)

In the repo that owns the change, create `openspec/changes/<change-id>/`:

- `proposal.md` — why, what, non-goals, impact. Cite ADRs by ID.
- `design.md` — mechanism and trade-offs, including rejected alternatives.
- `tasks.md` — ordered, independently verifiable slices.
- `specs/<capability>/spec.md` — **delta** requirements (`ADDED` / `MODIFIED` / `REMOVED`)
  as WHEN/THEN scenarios.

Read before drafting: `architecture/adr/README.md`, this repo's `docs/adr/README.md`,
and any `architecture/design/` contract the change touches.

**Cross-repo change?** If the change alters a contract in `architecture/design/`, the
contract edit is a PR in the architecture repo. It merges first (and gets tagged); the
project PRs bump `.architecture-version` and implement it.

## 2. Promote durable rules to ADRs

Ask of each decision in `design.md`: *would this still be true and enforced after the
feature ships, and could a future PR break it without knowing?* Only those become ADRs.

- Binds more than one repo → global ADR here (`G-NNNN`).
- Binds one repo → local ADR in that repo (`<X>-NNNN`).
- Contradicts an accepted rule → new ADR with `Supersedes:`; mark the old one
  `superseded by …` (the only edit an accepted ADR ever gets).

Expect most of `design.md` **not** to become ADR material. Mechanism stays in design.

## 3. Review & merge

One PR contains the code, the OpenSpec change, and any new local ADR. Reviewers see the
why (ADR), the what (spec delta), and the how (design) together. On merge (or in the
final commit of the PR): `openspec archive <change-id>` folds the deltas into
`openspec/specs/` and removes the change folder. Git keeps the history.

## 4. Work tracking (Jira)

- **Story** = summary of proposal + a **link** to the PR / spec. Do not paste the spec
  into Jira; it would immediately start drifting.
- **Sub-task** per `tasks.md` slice, each self-contained so a person or a cheaper model
  can pick it up cold (see `templates/subtask.md`):
  target files · contract · ADR rule IDs **with the rule text pasted** · verify command ·
  dependencies.

Pasting rule text into sub-tasks is deliberate: sub-tasks live for days, and a snapshot
is what the implementer needs. The ADR remains the source of truth.

## Enforcement

| Check | Where |
|-------|-------|
| Every cited `X-NNNN Rn` exists, is accepted, and is citable from this repo | `scripts/check-adr-refs.sh` in CI |
| ADR indexes match the ADR files | `scripts/gen-adr-index.sh --check` in CI |
| Behavior changed → spec updated; contradiction → superseding ADR | PR template checklist + agent review |
