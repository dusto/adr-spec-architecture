# Process: from idea to merged change

```
 1. Draft               2. Decide (ADR PR here)      3. Implement (code PR)       4. Work
 ──────────────         ─────────────────────────    ─────────────────────────    ──────────
 openspec/changes/<id>  only if a permanent rule:    code + spec delta in the     Jira Story links
 in the code repo:      one ADR per PR, merged as    code repo, cites ACCEPTED    both PRs; sub-tasks
 proposal, design,      accepted | rejected |        ADRs; `openspec archive`     are self-contained
 tasks, spec deltas     withdrawn                    before merge                 slices
```

## 1. Draft (any model, ideally a frontier one)

In the code repo that owns the change, create `openspec/changes/<change-id>/`:

- `proposal.md`: why, what, non-goals, impact. Cite ADRs by ID.
- `design.md`: mechanism and trade-offs, including rejected alternatives. Mark which
  decisions are going to ADR PRs.
- `tasks.md`: ordered, independently verifiable slices.
- `specs/<capability>/spec.md`: **delta** requirements (`ADDED` / `MODIFIED` / `REMOVED`)
  as WHEN/THEN scenarios.

Read before drafting: `adr/global/README.md`, `adr/<repo>/README.md`, and any
`design/` contract the change touches (at the pinned tag).

## 2. Decide: ADR PRs in this repo, before the code

Ask of each decision in `design.md`: *would this still be true and enforced after the
feature ships, and could a future PR break it without knowing?* Only those become ADRs.
Expect most of `design.md` **not** to.

For each one, open **one PR here** with one ADR (`templates/adr.md`):

- Binds more than one repo → `adr/global/G-NNNN`. Binds one → `adr/<repo>/<X>-NNNN`.
- Contradicts an accepted rule → `Supersedes:` it; mark the old one `superseded`.
- Considered alternatives worth remembering can be their own ADRs, merged as
  `rejected` (see B-0003). <!-- adr-check:ignore -->
- **The PR always merges**, with its final status: `accepted`, `rejected`, or
  `withdrawn`. Rejected and withdrawn ADRs get an `## Outcome`. This is what keeps
  rejected decisions instead of losing them with a closed branch.

If the decision is rejected, revise the draft (step 1) before writing code.

**Cross-repo contract change?** Edit `design/contracts/` in this repo too (with or
alongside a global ADR), merge, **tag**. Code PRs bump `.architecture-version`.

## 3. Implement: code PR in the code repo

One PR contains the code and the OpenSpec change. It may cite only **accepted** ADRs
(G-0005 R7), so CI fails until the ADR PR has merged. Before merge,
`openspec archive <change-id>` folds the deltas into `openspec/specs/` and removes the
change folder. Git keeps the history.

If the code PR is rejected, nothing is lost: the decision already lives here. If the
decision itself turns out wrong, write a superseding ADR.

## 4. Work tracking (Jira)

- **Story** = summary of the proposal + **links** to the ADR PR(s), code PR, spec, and
  contract tag. Do not paste docs into Jira; they would drift.
- **Sub-task** per `tasks.md` slice, self-contained so a person or a cheaper model can
  pick it up cold (`templates/subtask.md`): target files · contract · ADR rule IDs
  **with rule text pasted** · verify command · dependencies.

Pasting rule text into sub-tasks is deliberate: sub-tasks live for days, and a
snapshot is what the implementer needs. The ADR stays the source of truth.

## Enforcement

| Check | Where |
|-------|-------|
| ADR files: registered directory, prefix, valid status, `Outcome` on rejected/withdrawn | `check-adr-refs.sh` (this repo's CI) |
| Code repos contain no ADRs | `check-adr-refs.sh` (code repo CI) |
| Every cited `X-NNNN Rn` exists, is accepted, and is the repo's own or global | `check-adr-refs.sh` (every repo's CI, against `main`) |
| ADR indexes match ADR files | `gen-adr-index.sh --check` (this repo's CI) |
| Behavior changed → spec delta; decision → ADR PR first | PR templates + agent review |
| Each `adr/<repo>/` approved by its team | CODEOWNERS |
