# Process: from initiative to archived change

```
 0. Initiative (RFC)      1. Decide (ADR PRs)      2. Draft (Store PR)       3. Implement (Code PRs)    4. Archive & Roll up
 ─────────────────────    ─────────────────────    ─────────────────────     ───────────────────────    ─────────────────────
 For multi-repo /         One ADR per PR here,     1 work item <-> 1         Multiple commits / PRs     Once all code merges:
 topology / contract      merged BEFORE code:      openspec/changes/<id>/    across 1+ code repos,      `openspec archive` +
 work: rfcs/RFC-NNNN      accepted | rejected |    in this store: proposal,  linking the store PR and   roll up `architecture/`
 slices into work items   withdrawn (+ comments)   design, tasks, deltas     citing ACCEPTED ADRs       diagrams in one PR
```

## 0. Initiative / system-level design (RFC — when needed)

For work that spans multiple repositories, changes a cross-repo contract, or alters
system topology/datastores, start with an **initiative design PR** in
`rfcs/RFC-NNNN-<slug>.md` (`templates/rfc.md`):

- Captures the problem, **target C4 L1–L2 system/flow diagram**, affected repos,
  contract impact, permanent rules needing ADRs, and the **proposed work-item breakdown**.
- Reviewed and signed off by architecture owners and affected repo teams (CODEOWNERS),
  then merged as `approved` before individual work items start.
- Once all child work items have shipped and `architecture/` diagrams have rolled up,
  mark the RFC `implemented` and **freeze it** (living truth lives in `architecture/`,
  `adr/`, and `openspec/specs/`).
- **Skip this step** for straightforward single-repo work with no topology or contract
  impact—go directly to work item + Step 2.

## 1. Decide: ADR PRs in this repo, before code

Ask of each decision in an RFC or change `design.md`: *would this still be true and
enforced after the feature ships, and could a future PR break it without knowing?* Only
those become ADRs. Expect most implementation choices in `design.md` **not** to.

For each one, open **one PR here** with one ADR (`templates/adr.md`):

- Binds more than one repo → `adr/global/G-NNNN`. Binds one → `adr/<repo>/<X>-NNNN`.
- Contradicts an accepted rule → `Supersedes:` it; mark the old one `superseded`.
- Considered alternatives worth remembering can be their own ADRs, merged as
  `rejected` (see B-0003). <!-- adr-check:ignore -->
- **The PR always merges**, with its final status: `accepted`, `rejected`, or
  `withdrawn`. Rejected and withdrawn ADRs get an `## Outcome`. This keeps rejected
  decisions searchable instead of losing them with a closed branch.

If the decision is rejected, revise the RFC or draft before writing code.

### Review, sign-off, and signaling outcomes

ADRs, RFCs, `architecture/` diagram updates, and contract changes require PR review and
CODEOWNERS sign-off before merge:

- **Sign-off (CODEOWNERS + branch protection)**: each `adr/<repo>/` and
  `openspec/specs/<repo>/` is approved by that repo's owners; `adr/global/`,
  `architecture/`, `rfcs/`, and `openspec/specs/contracts/` are approved by architecture
  owners and affected provider/consumer owners. Record the PR number and approvers in
  the ADR header (`PR:` and `Sign-off:`).
- **PR labels for lifecycle state**: e.g. `adr:proposed` while open, then
  `adr:accepted`, `adr:rejected`, `adr:withdrawn`, and `adr:supersedes`. Applying a
  final decision label can trigger `.github/workflows/archive-adr-discussion.yml`.
- **Voting / consensus options**: pair CODEOWNERS sign-off with native PR approvals,
  reactions (`👍`/`👎`/`👀`), or structured vote comments (`/accept`, `/reject`,
  `/withdraw`) according to team formality.

### Capturing PR comments in the ADR

Before an ADR PR merges, capture its reviews, conversation comments, inline review
threads, labels, and reaction tallies at the bottom of the ADR inside
`<!-- adr-discussion:start -->` .. `<!-- adr-discussion:end -->`:

- Run `scripts/archive-pr-comments.sh <pr-number> <adr-file>` (or let
  `.github/workflows/archive-adr-discussion.yml` run on a final `adr:*` label).
- Keep `## Context` and `## Outcome` concise; the archive preserves verbatim history.

### Avoiding agent token waste on long discussions

Three progressive-disclosure layers keep context lean:

1. **Generated index (`adr/<dir>/README.md`)** — every accepted rule inline; zero
   discussion tokens.
2. **Decision body (above `<!-- adr-discussion:start -->`)** — read via
   `scripts/read-adr.sh <adr-file>`.
3. **Discussion archive (below `<!-- adr-discussion:start -->`)** — read with
   `--with-discussion` **only** when researching past debate, reopening a
   rejected/withdrawn ADR, or writing a superseding ADR.

Both `scripts/gen-adr-index.sh` and `scripts/check-adr-refs.sh` ignore everything inside
the discussion archive markers.

## 2. Draft: OpenSpec change in this store

For each deliverable work item, create **one** `openspec/changes/<change-id>/` folder in
this central store (either from this repo directly or from a configured code repo via
OpenSpec Store):

- `proposal.md`: `- Scope: <global | repo1[, repo2]>` (G-0006 R8), why, what, non-goals,
  impact, parent RFC link (if any), and cited accepted ADR IDs.
- `design.md` *(optional for trivial changes)*: implementation mechanisms and trade-offs
  for this work item (C4 L3–L4). Must declare
  `Architecture diagram impact: none | updates architecture/<file>` at the top, and flag
  any permanent rules going to ADR PRs.
- `tasks.md`: ordered, independently verifiable execution checklist (annotated with
  target repo when a change spans multiple repos).
- `specs/contracts/<contract>/spec.md` and/or `specs/<repo>/<capability>/spec.md`:
  **delta** requirements (`ADDED` / `MODIFIED` / `REMOVED`) as `SHALL`/`MUST` and
  `WHEN`/`THEN` scenarios.

Read before drafting: `adr/global/README.md`, relevant `adr/<repo>/README.md`,
`architecture/system-overview.md`, and relevant living specs in `openspec/specs/`.

### Cross-repo contract changes

Machine-readable wire schemas (`.proto`, OpenAPI, Avro, GraphQL, JSON Schema) stay in
code—either in the provider repo or a dedicated schema/IDL repo—where compilers and
linters check breaking changes mechanically. Do **not** duplicate full schema definitions
in Markdown.

Use `openspec/specs/contracts/<name>/spec.md` for the **shared behavioral contract**
(idempotency windows, retry/error semantics, ordering guarantees, compatibility rules)
that schemas alone do not express, linking to the wire schema in code. This namespace is
most valuable for multi-owner contracts (such as shared event buses) or neutral
cross-team review boundaries; teams with simple single-provider APIs may alternatively
keep those behavioral specs under `openspec/specs/<provider>/<capability>/spec.md`.

When a change adds or alters a shared contract (`openspec/specs/contracts/`), agree and
merge the contract change first—either as its own prerequisite work item/change or
approved via an RFC—before provider and consumer code implement it (G-0007 R4). If code
repos pin `.architecture-version`, cut a release tag after merge so code repos can bump
their pin deliberately.

## 3. Implement: code PR(s) in the code repo(s)

Code repositories hold only code and a config-only `openspec/config.yaml` pointing to
this store (G-0006 R1).

- Open a multi-repo workspace (`openspec workset open <name>`) so your editor and AI
  agents see both this store and the target code repo(s).
- Code PRs may merge incrementally across one or more commits and one or more code repos
  while the change's store PR stays open.
- Every code PR links its tracking work item and the open store change PR
  (`openspec/changes/<change-id>/`), and may cite only **accepted** ADRs (G-0006 R7).
- If a code PR is abandoned, nothing architectural is lost: ADRs and RFCs already live
  here.

## 4. Archive & diagram roll-up (merge once in the store)

Once **all** code PRs for the work item have merged:

1. Run `openspec archive <change-id>` in this store to fold delta specs into
   `openspec/specs/` and remove the change folder.
2. If `design.md` declared an `Architecture diagram impact`, roll up the topology or
   cross-repo flow changes into `architecture/` **in the same store archive PR**.
3. Merge the store PR once. Close the work item in your issue tracker only after this
   archive PR merges.
4. When the final work item of a parent RFC closes, mark the RFC `implemented`.

## Work tracking (issue tracker — tool-agnostic)

Do not mirror the repository tree into your issue tracker. The issue tracker owns
**planning, ownership, priority, and status**; this store owns the **normative spec and
execution checklist**.

| Issue tracker (coordination) | Architecture store (spec & execution) |
|---|---|
| **Initiative / Epic** — business outcome or program slice | Links to `rfcs/RFC-NNNN-<slug>.md` (when multi-repo / architectural); groups child work items |
| **Work item (Story / Task)** — one deliverable, one owner, one card | Maps **1:1** to one `openspec/changes/<name>/` folder linked in the description (`templates/work-item.md`) |
| **Acceptance criteria** — short, user-visible bullets for stakeholders | Detailed `SHALL`/`MUST` and `WHEN`/`THEN` scenarios in delta `spec.md` (if they disagree, trust the spec) |
| **Status, priority, sprint, assignee** | Ordered implementation checklist in `tasks.md` (**do not mirror into sub-tasks**) |

Copying `tasks.md` into sub-tasks creates board noise, weakens the checklist inside the
agent's context, and forces maintaining two copies of the same steps.

## Publishing to a docs portal / wiki (optional)

Because ADRs, living diagrams (`architecture/`), RFCs (`rfcs/`), and specs are all plain
Markdown with text-based diagrams, any Markdown-to-wiki exporter or static docs site can
publish straight from this single repository without maintaining duplicate wiki pages by
hand. Keep Git as the sole source of truth.

## Enforcement

| Check | Where |
|-------|-------|
| ADR files: registered directory, prefix, valid status, `Outcome` on rejected/withdrawn, well-formed discussion archive markers | `check-adr-refs.sh` (store CI) |
| Store metadata (`.openspec-store/store.yaml`) present | `check-adr-refs.sh` (store CI) |
| Every active repo in `REGISTRY.md` and every contract in `openspec/specs/contracts/` appears in `architecture/system-overview.md` | `check-adr-refs.sh` (store CI) |
| Code repos contain no ADRs and no local `openspec/specs/` or `openspec/changes/`; `openspec/config.yaml` points to this store | `check-adr-refs.sh` (code repo CI) |
| Every cited `X-NNNN Rn` exists, is accepted, and matches the file's repo/change scope | `check-adr-refs.sh` (every repo's CI, against `main`) |
| ADR indexes match ADR files (ignoring discussion archives) | `gen-adr-index.sh --check` (store CI) |
| PR comments, reviews, labels, and reactions archived before ADR merge | `archive-pr-comments.sh` / `archive-adr-discussion.yml` + PR checklist |
| Agents skip discussion archives by default | `agents/shared-rules.md` + `scripts/read-adr.sh` + `openspec/config.yaml` |
| Topology/contract changes rolled up into `architecture/` on archive | `openspec/config.yaml` rules + PR template + review |
| Per-repo and cross-repo ownership approved by owners | CODEOWNERS + branch protection |
