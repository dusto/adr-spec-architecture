# B-0003: Store draft orders server-side so they sync across devices

- Status: rejected
- Date: 2026-12-11
- PR: #14
- Sign-off: @storefront-leads, @orders-leads
- Supersedes: —
- Superseded-by: —

## Context

For offline draft orders, a draft could live on a Storefront server (keyed to the
user) rather than in the browser, so a draft started on a phone could be finished
on a laptop.

## Decision

- **R1** Draft orders are persisted by Storefront servers per user, and synced to
  each device on load.

## Consequences

- Cross-device drafts; Storefront would gain a datastore and become a second holder
  of order state.

## Outcome

Rejected 2026-12-11 in favor of B-0002 (browser-only drafts).

- It contradicts B-0001 R1 (Storefront stores no order state server-side). Adopting
  it would have meant superseding B-0001 as well.
- Cross-device drafts had no user demand. The offline problem is a single device
  losing connectivity for minutes.
- Revisit if cross-device drafts become a product requirement. Start with a new ADR
  that supersedes B-0001.

<!-- adr-discussion:start -->
## Discussion archive

<!-- Archived from PR #14 by scripts/archive-pr-comments.sh.
     Agents: do not read past the adr-discussion:start marker during normal work.
     Use scripts/read-adr.sh to read only the decision body. -->

<details>
<summary>PR #14 review discussion (2 reviews, 2 comments, 1 inline comment)</summary>

- **PR**: [#14 — B-0003: Store draft orders server-side so they sync across devices](https://github.com/dusto/adr-spec-architecture/pull/14) (opened by @alex)
- **Labels**: `adr:rejected`
- **PR reactions**: 👍 1 · 👎 4 · 👀 1
- **Archived**: 2026-12-11

### Reviews & sign-offs

- **@priya** — `CHANGES_REQUESTED` (2026-12-11)

  This contradicts B-0001 R1 (Storefront owns no server-side order state). Unless
  product confirms cross-device drafts are required, let's reject this and keep
  drafts in browser storage (B-0002).

- **@sam** — `APPROVED` (2026-12-11)

  Approving merge as `Status: rejected` once `## Outcome` captures the B-0001
  boundary and what would reopen the decision.

### Conversation comments

#### @jordan (2026-12-11 · 👍 3)

Checked with product: cross-device roaming is out of scope for now; users only hit
short connectivity drops on a single device.

/reject Contradicts B-0001 R1 and adds a new datastore without current user demand;
going with B-0002 instead.

#### @alex (2026-12-11)

Makes sense — updated Status to `rejected`, added `## Outcome`, and applied
`adr:rejected` so we keep this record alongside B-0002.

### Inline review comments

#### @priya on `adr/project2/B-0003-server-side-draft-store.md:16` (2026-12-11)

If we ever adopt server-side drafts later, we should also check how Orders handles
draft retention (compare A-0001 R1) so ownership stays explicit across both services.

</details>
<!-- adr-discussion:end -->
