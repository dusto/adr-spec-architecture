## What changes

<!-- Initiative RFC, ADR decision, OpenSpec change/archive, living architecture diagram, process, or tooling? -->

## Initiative / RFC PRs (`rfcs/`)

- [ ] Includes target C4 L1–L2 diagram, affected repos, contract/ADR impact, and proposed work-item breakdown
- [ ] Reviewed and signed off by architecture owners + affected repo owners (CODEOWNERS)
- [ ] Status set (`approved`, `implemented`, or `abandoned` with `## Outcome`)

## ADR PRs (`adr/`)

- [ ] One decision per PR, in `adr/<repo>/` (or `adr/global/`)
- [ ] Reviewed and signed off by CODEOWNERS (and any team vote/consensus recorded)
- [ ] Decision label applied (`adr:accepted`, `adr:rejected`, `adr:withdrawn`, and `adr:supersedes` if replacing an accepted ADR)
- [ ] Final status, `PR:`, and `Sign-off:` set **before merge**: `accepted`, `rejected`, or `withdrawn` (G-0006 R6). This PR merges whatever the outcome.
- [ ] Rejected/withdrawn: `## Outcome` says why and what would reopen it
- [ ] Superseding: old ADR set to `superseded` + `Superseded-by:`; nothing else in an accepted ADR edited (G-0006 R4)
- [ ] PR discussion archived below `<!-- adr-discussion:start -->` (`scripts/archive-pr-comments.sh` or `archive-adr-discussion` workflow)
- [ ] Number is still free on `main` (renumber if another PR took it)
- [ ] `scripts/gen-adr-index.sh adr/<dir>` re-run

## OpenSpec change / archive & contract PRs (`openspec/`, `architecture/`)

- [ ] Linked 1:1 to a work item in the issue tracker (no sub-task mirroring of `tasks.md`)
- [ ] `proposal.md` declares `- Scope:` matching `REGISTRY.md` (G-0006 R8)
- [ ] `design.md` declares `Architecture diagram impact: none | updates architecture/<file>`
- [ ] Any permanent rules have **accepted** ADR PRs merged first (G-0006 R6–R7)
- [ ] Cross-repo contract change (`openspec/specs/contracts/`)? Additive within major version or bumps major (G-0007 R2); reviewed by provider + consumer owners; tag to cut after merge if repos pin `.architecture-version` (G-0007 R4)
- [ ] Archiving a change? All code PR(s) have merged, `openspec archive <id>` run, and any `architecture/` diagram roll-up included in this PR

## New repo

- [ ] `REGISTRY.md` row + `adr/<dir>/` + `openspec/specs/<dir>/` + `CODEOWNERS` entry + node in `architecture/system-overview.md`
