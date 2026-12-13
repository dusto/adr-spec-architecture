<!--
Work item template (Story / Task) for any issue tracker.
Rule: 1 work item <-> 1 OpenSpec change folder in the central store.
Do NOT paste specs or mirror `tasks.md` into issue-tracker sub-tasks: the issue tracker
is for planning, ownership, and status; the store holds the normative spec and execution
checklist. If the ticket and the spec disagree, trust the spec.
-->

## Summary

<2–4 sentences from proposal.md: user/system problem and deliverable outcome.>

## Links

- **Spec (authoritative):** `adr-spec-architecture/openspec/changes/<change-id>/` (PR: `<url>`)
- **Living spec after archive:** `adr-spec-architecture/openspec/specs/<repo-or-contracts>/<capability>/spec.md`
- **Parent initiative / RFC (if multi-repo):** `adr-spec-architecture/rfcs/RFC-NNNN-<slug>.md`
- **ADR PR(s), decided first:** `<IDs + urls + outcome>`
- **Code PR(s):** `<repo1#pr>`, `<repo2#pr>`

## Acceptance criteria (stakeholder summary)

<!-- Short, user-visible bullets. Detailed SHALL/MUST + WHEN/THEN scenarios live in the OpenSpec delta spec. -->

- <User-visible outcome 1>
- <User-visible outcome 2>

## Done when

- All code PR(s) for this work item have merged.
- `openspec archive <change-id>` (and any `architecture/` diagram roll-up) has merged in `adr-spec-architecture`.
