# tedmosby

tedmosby is a Claude Code plugin that gives a technical architect a repeatable,
artifact-producing workflow for turning messy inputs — vague requirements, meeting
transcripts, existing systems, estimation tables — into clear, sourced, continuously
maintained architecture artifacts. Its spine is **a method that drives toward artifacts**:
every skill enforces good architectural reasoning and leaves behind a concrete deliverable.
The framework is built around a **living engagement workspace** — one self-contained directory
per project that accumulates understanding over time — and a **drift** operation that folds
daily new information into every artifact, keeping the whole set current and every change
traced back to its source.

---

## Install

```sh
# 1. Add the dev marketplace to Claude Code
claude plugin marketplace add /path/to/tedmosby/.claude-plugin/marketplace.json

# 2. Install the plugin
claude plugin install tedmosby
```

The `using-tedmosby` orientation skill is injected automatically on every session start via
the SessionStart hook. If the working directory contains an active workspace `_status.md`,
its contents are also injected so every session resumes with full engagement context.

---

## Workspace model

One directory per engagement. Everything — inputs, artifacts, diagrams, estimates, and
history — lives together in that directory.

```
<engagement>/
  _status.md          # dashboard: phase, open-questions count, last drift date, doc index
  requirements.md     # facts | assumptions | acceptance criteria + Change History
  decisions.md        # ADR-lite log (context → decision → consequences) + Change History
  risks.md            # risk register (impact / likelihood / mitigation) + Change History
  architecture.md     # system model + inline mermaid diagrams + Change History
  open-questions.md   # running unknowns, each tagged to who can answer it
  glossary.md         # domain terms, to kill ambiguity early
  diagrams/           # mermaid source files referenced by the docs
  estimates/          # filled input CSVs, rationale docs
  inbox/              # raw dated inputs for provenance, e.g. 2026-06-27-standup.md
```

**History model:** each living artifact carries a `## Change History` section. New
information appends a dated entry (what changed + the source file in `inbox/`). No git
literacy required to follow the history.

---

## Skills, agent, and commands

### Skills and agent

| Name | Type | What it does | What it produces |
|---|---|---|---|
| `using-tedmosby` | skill | Orientation — workspace model, posture, skill router. Loaded automatically each session. | — |
| `init-engagement` | skill | Short intake interview, then scaffolds the workspace directory from templates. | `<engagement>/` folder seeded with all living docs |
| `analyzing-requirements` | skill | Interrogates vague or shady requirements; separates confirmed facts from assumptions; flags ambiguities, risks, and acceptance criteria. | `requirements.md`, `open-questions.md`, `risks.md` |
| `distilling-transcripts` | skill | Ingests a meeting or conversation transcript; extracts decisions (attributed), action items, constraints, and new open questions. | `decisions.md`, `open-questions.md` (copy in `inbox/`) |
| `analyzing-systems` | **agent** (read-only) | Sweeps an existing codebase or system; maps architecture, dependencies, boundaries, data flows, tech debt. Does not modify any file. | Structured findings report → `architecture.md` + `risks.md` |
| `diagramming` | skill | Generates and maintains mermaid diagrams (sequence, flowchart, ER, state, C4-style). Mermaid only — no external tools. | Inline mermaid block in the owning doc + `.mmd` source in `diagrams/` |
| `estimating` | skill | Fills the estimation input columns at a chosen stance (lower / stable / higher). Never writes the formula columns (`Best case man-hours`, `Calculated man-hours`, `Worst case man-hours`, `Calculated size`, `CONE of Uncertainty`). | Paste-ready CSV (input columns only) + rationale doc in `estimates/` |
| `drift` | skill | Reconciliation operation. Reads all living docs + new inbox input, computes the delta, walks you through contradictions, and applies sourced updates across every affected document. | Targeted edits across all docs + dated Change History entries + refreshed `_status.md` |

### Slash commands

| Command | What it does |
|---|---|
| `/tedmosby-init` | Scaffold a new engagement workspace (`init-engagement` skill) |
| `/tedmosby-ingest <file\|paste>` | Save new input to `inbox/` and route it to the right skill |
| `/tedmosby-drift` | Reconcile the latest input across all docs (`drift` skill) |
| `/tedmosby-status` | Print the current `_status.md` dashboard |
| `/tedmosby-estimate <csv> [lower\|stable\|higher]` | Run the estimation skill on a feature table |
| `/tedmosby-diagram <what>` | Generate or update a mermaid diagram |

---

## Operating posture

**Always ask by default.** Before producing anything, tedmosby interrogates you with pointed,
one-at-a-time questions. This keeps the artifact grounded in explicit, confirmed information.

**Escape hatch — "just decide".** At any point you can say "just decide" (or similar). tedmosby
then proceeds on best judgment and records every choice as an explicitly labeled **assumption**
in the relevant document, so it can be challenged or confirmed later. The mode is chosen per
task, not globally.

```mermaid
flowchart TD
    A[New input arrives] --> B{Just decide?}
    B -- No --> C[Ask one-at-a-time questions]
    C --> D[Confirmed answer]
    D --> E[Update artifact — cite inbox source]
    B -- Yes --> F[Proceed on best judgment]
    F --> G[Log each choice as labeled assumption]
    G --> E
    E --> H[Append dated Change History entry]
    H --> I[Refresh _status.md]
```
