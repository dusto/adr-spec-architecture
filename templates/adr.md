# <PREFIX>-NNNN: <Decision as a statement, e.g. "Clients never retry without an idempotency key">

<!--
LOCATION: the architecture repo only (G-0005 R1): adr/global/ if it binds more than one
repo, else adr/<repo>/. One decision per PR, opened BEFORE the code that depends on it.
SCOPE: only rules that outlive the feature and that a future change could break
without knowing. Mechanism, trade-offs, and "how" belong in the change's design.md.
STATUS: the PR merges with a final status: accepted | rejected | withdrawn.
Once merged as accepted, never edited, except to mark it superseded.
-->

- Status: proposed | accepted | rejected | withdrawn | superseded
- Date: YYYY-MM-DD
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
