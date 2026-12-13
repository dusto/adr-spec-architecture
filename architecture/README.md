# System architecture & living diagrams

Living, **high-level** views of how the repositories, datastores, external systems, and
cross-repo contracts fit together **now**. Unlike ADRs (append-only decisions) and RFCs
(point-in-time initiative designs), files here are edited in place as the system evolves;
Git history is the record.

## What belongs here (zoom boundary)

Keep diagrams here at **C4 Level 1–2** (system context, containers/repos, datastores,
external dependencies, and cross-repo flows). Keeping the zoom level high is what keeps
diagrams from rotting:

| Level | Belongs in | Lifespan |
|---|---|---|
| Permanent rules & constraints | `adr/` | Append-only |
| **System topology & cross-repo flows (C4 L1–L2)** | **`architecture/` (here)** | **Living** — rolled up when topology/contracts change |
| Behavioral specs & cross-repo contracts | `openspec/specs/` | Living — folded by `openspec archive` |
| Initiative / Epic-level proposal & breakdown | `rfcs/` | Point-in-time (`draft` → `approved` → `implemented`) |
| Single-change implementation design (C4 L3–L4) | `openspec/changes/<id>/design.md` | Ephemeral — archived with the change |

Do **not** put internal classes, file paths, or tuning parameters here; those live in
ephemeral change `design.md` files and in code.

## Layout

| Path | What it holds |
|------|---------------|
| [`system-overview.md`](system-overview.md) | Top-level container/boundary diagram, ownership, active cross-cutting rules |
| [`flows/`](flows/) | Key cross-repo end-to-end flows (only flows that cross repository boundaries) |

## Diagram format guidelines

Use **text-based, diffable diagrams-as-code** committed in Git so pull requests can diff
them, AI agents can update them, and Markdown doc publishers/wiki exporters can render
them cleanly:

- **Default: Mermaid inline in Markdown** — renders natively in Git hosts and works with
  standard Markdown-to-wiki exporters without a build step. Well suited for small/medium
  topologies and all sequence/flow diagrams.
- **Optional for larger topologies: model-as-code (e.g. LikeC4, Structurizr DSL)** — define
  containers and relationships once in a model file and generate static images (SVG/PNG)
  or Mermaid views via a `gen-diagrams` script checked in CI.
- **Never maintain two handwritten diagram sources for the same view.** If you generate
  images from a model, treat the model as the single source of truth and verify exported
  outputs in CI.

## Keeping diagrams up to date (roll-up triggers)

Every OpenSpec change `design.md` declares `Architecture diagram impact: none | updates architecture/<file>`.
Update diagrams here **in the same store archive PR** whenever a change:

1. Adds, removes, or splits a repository/service or datastore.
2. Adds or modifies a cross-repo contract (`openspec/specs/contracts/`) or event flow.
3. Adds or removes an external system integration.
4. Changes data ownership across repositories.

CI checks (`scripts/check-adr-refs.sh`) verify that every active repository in
[`REGISTRY.md`](../REGISTRY.md) and every contract under `openspec/specs/contracts/` is
represented in [`system-overview.md`](system-overview.md), and that all cited ADRs are
accepted.
