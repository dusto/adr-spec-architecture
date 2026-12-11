# <PREFIX>-NNNN: <Decision as a statement, e.g. "Clients never retry without an idempotency key">

<!--
LOCATION: the architecture repo only (G-0005 R1): adr/global/ if it binds more than one
repo, else adr/<repo>/. One decision per PR, opened BEFORE the code that depends on it.
SCOPE: only rules that outlive the feature and that a future change could break
without knowing. Mechanism, trade-offs, and "how" belong in the change's design.md.
REVIEW & SIGN-OFF: decided via PR review (CODEOWNERS), optional status labels
(adr:accepted | adr:rejected | adr:withdrawn | adr:supersedes), and team voting
conventions (PR approvals, reactions, or structured vote comments).
STATUS: the PR merges with a final status: accepted | rejected | withdrawn.
Before merge, archive the PR discussion below the adr-discussion:start marker using
scripts/archive-pr-comments.sh (or the archive-adr-discussion workflow).
Once merged as accepted, never edited, except to mark it superseded.
-->

- Status: proposed | accepted | rejected | withdrawn | superseded
- Date: YYYY-MM-DD
- PR: #NN
- Sign-off: <@approver1, @approver2 or @org/team>
- Supersedes: — | <ID>
- Superseded-by: — | <ID>

## Context

<What forced a decision? 1–3 short paragraphs.>

## Decision

- **R1** <One enforceable rule, phrased so a reviewer can say yes/no to a diff.>
- **R2** <…>

## Consequences

- <What becomes easier, harder, or required as a result.>

## Outcome

<!-- Required for rejected/withdrawn; delete for accepted. -->
<Rejected|Withdrawn YYYY-MM-DD. Why. What was chosen instead (ID). What would reopen it.>

<!-- adr-discussion:start -->
## Discussion archive

<!-- Populated before merge by scripts/archive-pr-comments.sh (or the
     archive-adr-discussion workflow). Agents: stop reading at the
     adr-discussion:start marker unless researching historical debate. -->

<details>
<summary>PR #NN review discussion</summary>

_Captured automatically from the ADR PR before merge._

</details>
<!-- adr-discussion:end -->
