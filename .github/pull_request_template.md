## What changes

<!-- ADR decision, cross-repo design/contract, process, or tooling? -->

## ADR PRs

- [ ] One decision per PR, in `adr/<repo>/` (or `adr/global/`)
- [ ] Reviewed and signed off by CODEOWNERS (and any team vote/consensus via PR approvals, reactions, or vote comments recorded)
- [ ] Decision label applied (`adr:accepted`, `adr:rejected`, `adr:withdrawn`, and `adr:supersedes` if replacing an accepted ADR)
- [ ] Final status, `PR:`, and `Sign-off:` set **before merge**: `accepted`, `rejected`, or `withdrawn` (G-0005 R6). This PR merges whatever the outcome.
- [ ] Rejected/withdrawn: `## Outcome` says why and what would reopen it
- [ ] Superseding: old ADR set to `superseded` + `Superseded-by:`; nothing else in an accepted ADR edited (G-0005 R4)
- [ ] PR discussion archived below `<!-- adr-discussion:start -->` (`scripts/archive-pr-comments.sh` or `archive-adr-discussion` workflow)
- [ ] Number is still free on `main` (renumber if another PR took it)
- [ ] `scripts/gen-adr-index.sh adr/<dir>` re-run

## Design / contract PRs

- [ ] Reviewed and signed off by architecture owners + affected provider/consumer owners (CODEOWNERS)
- [ ] Any new permanent cross-repo rule has an accepted ADR PR first
- [ ] Additive within its major version, or bumps the major (G-0002 R2)
- [ ] Tag to cut after merge, and the project PRs that will bump `.architecture-version`:

## New repo

- [ ] `REGISTRY.md` row + `adr/<dir>/` + CODEOWNERS entry
