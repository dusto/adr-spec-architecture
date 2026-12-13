# Tasks: offline-draft-orders

<!-- Authoritative execution checklist for implementers and agents.
     Do not mirror these tasks into issue-tracker sub-tasks. -->

0. [x] Decide: ADR PRs in `adr-spec-architecture` merged (B-0002 accepted, B-0003 rejected) <!-- adr-check:ignore -->
1. [ ] (`adr-spec-project2`) Draft store: IndexedDB wrapper (`saveDraft`, `listDrafts`, `deleteDraft`), id + key minted on save
2. [ ] (`adr-spec-project2`) Submitter: replays drafts on `online` + backoff; deletes on `201`/`409`; surfaces `422`
3. [ ] (`adr-spec-project2`) Checkout: offline confirm → `saveDraft` → confirmation page with "pending submission" badge
4. [ ] (`adr-spec-architecture`) Archive: once all code PRs have merged, run `openspec archive offline-draft-orders` to fold deltas into `openspec/specs/project2/checkout/spec.md`
