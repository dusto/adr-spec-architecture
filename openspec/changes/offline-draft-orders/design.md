# Design: Offline draft orders

- Architecture diagram impact: none (browser-local storage only; no new service, server datastore, or cross-repo flow)

## Decisions

1. **Mint the id and key at draft creation.** Both are UUIDv7 (G-0004 R1). Because they
   never change, any number of submission attempts collapse into one order
   (G-0007 R3). → *ADR PR → accepted as B-0002 R2*: a future "regenerate key on retry"
   tweak would silently break deduplication.
2. **Drafts live in IndexedDB.** → *ADR PR → accepted as B-0002 R1*: "browser only, never
   server". Persisting server-side would violate B-0001 R1, and that is exactly
   the kind of rule someone could later break without knowing.
3. **Submission trigger:** the `online` event plus a retry with exponential backoff
   (1s → 60s cap). *Not an ADR:* tuning this is a normal edit.
4. **Draft UI:** a confirmation page with a "pending submission" badge, using the
   final `id`. *Not an ADR:* this is presentation.

## Rejected alternatives

- **Service-worker Background Sync only:** not available in all target browsers.
  Kept as a progressive enhancement idea, not a design decision.
- **Server-side draft store:** violates B-0001 R1 (see 2). Recorded as its own ADR and
  merged as **rejected** (B-0003), so the reasoning outlives this change. <!-- adr-check:ignore -->

## Risks

- Orders' behavior on replay is promised by the global rule (G-0007 R3), not by
  Orders' local ADRs. Storefront depends only on the global rule (G-0006 R3).
