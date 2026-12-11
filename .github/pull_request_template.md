## What changes

<!-- Global ADR, cross-repo design/contract, process, or tooling? -->

## Checklist

- [ ] New/changed global rule → new `adr/G-NNNN-*.md`; nothing accepted was edited except to mark it superseded (G-0001 R4)
- [ ] Superseding? Old ADR set to `Status: superseded` + `Superseded-by:`
- [ ] `scripts/gen-adr-index.sh adr` re-run
- [ ] Contract change is additive within its major version, or bumps the major (G-0002 R2)
- [ ] Contract change: tag to cut after merge, and the project PRs that will bump `.architecture-version`:
- [ ] New repo? Prefix row added to `REGISTRY.md`
