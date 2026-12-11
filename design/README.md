# Cross-repo design & contracts

Living documents describing how repos fit together and communicate **now**. Unlike
ADRs (append-only decisions), files here are edited in place; Git history and release
tags are the record.

| Path | What it holds |
|------|---------------|
| [`system-overview.md`](system-overview.md) | System boundaries, ownership, active cross-cutting rules, open questions |
| [`contracts/`](contracts/) | Versioned cross-repo API / event contracts (G-0002 R1) |

## Review, sign-off, and release flow

1. **PR review & sign-off**: every change under `design/` goes through a PR in this
   repo and requires CODEOWNERS sign-off from architecture owners and the affected
   provider/consumer teams. Teams may pair required PR approvals with GitHub labels
   (e.g. `design:review`, `design:breaking`), reactions, or structured sign-off
   comments when coordinating across multiple teams.
2. **Rules become ADRs first**: if a design or contract change introduces a permanent
   cross-repo constraint — or contradicts an accepted rule — decide the global ADR
   (`adr/global/`) first (or alongside it) rather than burying the rule in prose
   (G-0005 R4, G-0005 R6).
3. **Contract compatibility**: changes within a contract's major version must be
   additive; breaking changes require a new major version (G-0002 R2).
4. **Merge and tag before implementation**: after sign-off and merge, cut a release
   tag (e.g. `v0.3.0`) before provider or consumer code repos implement the change
   (G-0002 R4). Code repos bump `.architecture-version` in their own PRs.
