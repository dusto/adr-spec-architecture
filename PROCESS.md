# Process: from idea to merged change

```
 1. Draft               2. Decide (ADR/Design PR)    3. Implement (code PR)       4. Work
 ──────────────         ─────────────────────────    ─────────────────────────    ──────────
 openspec/changes/<id>  reviewed & signed off here:  code + spec delta in the     Jira Story links
 in the code repo:      one ADR per PR, merged as    code repo, cites ACCEPTED    both PRs; sub-tasks
 proposal, design,      accepted | rejected |        ADRs; `openspec archive`     are self-contained
 tasks, spec deltas     withdrawn (+ PR comments)    before merge                 slices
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

## 2. Decide: ADR & design PRs in this repo, before the code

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

### Review, sign-off, and signaling outcomes on GitHub

Both **ADR PRs** and **cross-repo `design/` PRs** require review and formal sign-off
before merge:

- **Sign-off (CODEOWNERS + branch protection)**: each `adr/<repo>/` is approved by
  that repo's owners; `adr/global/` and `design/` are approved by architecture owners
  and the affected provider/consumer owners. Record the PR number and approvers in
  the ADR header (`PR:` and `Sign-off:`).
- **PR labels for lifecycle state**: use GitHub labels to make decision status visible
  and filterable in PR queues — e.g. `adr:proposed` while open, then `adr:accepted`,
  `adr:rejected`, `adr:withdrawn`, and `adr:supersedes` when replacing an earlier ADR.
  Applying a final decision label can also trigger automation (see
  `.github/workflows/archive-adr-discussion.yml`).
- **Voting / consensus options**: depending on team size and formality, teams can pair
  CODEOWNERS sign-off with:
  - *Native PR reviews* (default): `Approve` / `Request changes` with a minimum
    approval count.
  - *Reactions*: lightweight straw poll or quorum on the PR description or a pinned
    "Vote" comment (e.g. `👍` accept, `👎` reject, `👀` abstain).
  - *Structured vote comments / slash commands*: explicit comments such as `/accept`,
    `/reject <reason>`, `/withdraw <reason>`, or `+1` / `-1` with rationale when an
    explicit per-person audit trail or bot automation is wanted.

### Capturing PR comments in the ADR

Because GitHub PR threads are easy to lose track of (and hard to search alongside the
codebase), capture the full PR conversation into the ADR markdown before merge —
reviews/sign-offs, conversation comments, inline review threads, labels, and reaction
tallies:

- Run `scripts/archive-pr-comments.sh <pr-number> <adr-file>` (or let
  `.github/workflows/archive-adr-discussion.yml` run when a final `adr:*` label is
  applied).
- The script writes a collapsed `<details>` block at the **bottom** of the ADR wrapped
  in `<!-- adr-discussion:start -->` .. `<!-- adr-discussion:end -->`. Re-running is
  idempotent and never alters the ADR body above the marker.
- Keep `## Context` and `## Outcome` concise with the final rationale; the archive
  block preserves the full verbatim conversation.

### Avoiding agent token waste on long discussions

PR discussions can grow long, so agents must not ingest them by default. The repo uses
three progressive-disclosure layers:

1. **Generated index (`adr/<dir>/README.md`)** — contains every accepted rule inline.
   Agents read this first and spend **zero** tokens on discussion archives.
2. **Decision body (above `<!-- adr-discussion:start -->`)** — short Context,
   Decision rules, Consequences, and Outcome. When an agent needs more than the index,
   it reads only above the marker via `scripts/read-adr.sh <adr-file>` (which omits
   the archive and prints a one-line size summary).
3. **Discussion archive (below `<!-- adr-discussion:start -->`)** — full PR comment
   history. Agents pass `--with-discussion` (or read past the marker) **only** when
   explicitly researching past debate, reopening a rejected/withdrawn ADR, or writing
   a superseding ADR.

Both `scripts/gen-adr-index.sh` and `scripts/check-adr-refs.sh` ignore everything
inside `<!-- adr-discussion:start -->` .. `<!-- adr-discussion:end -->`, so verbatim
comments cannot break rule parsing or citation checks.

### Cross-repo design & contract PRs

**Cross-repo design or contract change?** Edit `design/` (e.g. `design/contracts/` or
`design/system-overview.md`) in a PR here, reviewed and signed off by architecture
owners plus affected provider/consumer teams (see `design/README.md`). If the change
introduces or alters a permanent cross-repo rule, merge the global ADR PR first (or
alongside it). After merge, **tag** this repo so code PRs can bump
`.architecture-version`.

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
| ADR files: registered directory, prefix, valid status, `Outcome` on rejected/withdrawn, well-formed discussion archive markers | `check-adr-refs.sh` (this repo's CI) |
| Code repos contain no ADRs | `check-adr-refs.sh` (code repo CI) |
| Every cited `X-NNNN Rn` exists, is accepted, and is the repo's own or global | `check-adr-refs.sh` (every repo's CI, against `main`) |
| ADR indexes match ADR files (ignoring discussion archives) | `gen-adr-index.sh --check` (this repo's CI) |
| PR comments, reviews, labels, and reactions archived before merge | `archive-pr-comments.sh` / `archive-adr-discussion.yml` + PR checklist |
| Agents skip discussion archives by default | `agents/shared-rules.md` + `scripts/read-adr.sh` |
| Behavior changed → spec delta; decision → ADR PR first | PR templates + agent review |
| Each `adr/<repo>/` and `design/` approved by its owners | CODEOWNERS + branch protection |
