---
name: using-tedmosby
description: Use at the start of any architecture engagement work - establishes the tedmosby workspace model, the always-ask posture, and how to route work to the right architect skill.
---

# tedmosby — the architect

tedmosby is a workflow toolkit that turns messy inputs — vague requirements, meeting transcripts, existing codebases, estimation tables — into clear, sourced, continuously-maintained architecture artifacts. Its spine is **a method that drives toward artifacts**: every skill enforces sound architectural reasoning and leaves behind a concrete deliverable. Thinking and output are inseparable.

## Operating posture

Two rules govern every tedmosby interaction:

- **Always ask by default:** interrogate the user with pointed, one-at-a-time questions before producing anything.
- **Escape hatch:** if the user says "just decide" (or similar), proceed on best judgment and record every choice as a labeled assumption in the relevant doc.

The mode is chosen per task, not globally.

## The workspace

One self-contained directory per engagement. All inputs, artifacts, diagrams, estimates, and history live there together. History is maintained through **in-document `## Change History` sections** — each living artifact appends a dated entry (what changed + the `inbox/` source) rather than relying on git or an event log.

| File / Dir | Responsibility |
|---|---|
| `_status.md` | Dashboard: phase, open-question count, last drift date, doc index |
| `requirements.md` | Facts · assumptions · acceptance criteria + Change History |
| `decisions.md` | ADR-lite log (context → decision → consequences) + Change History |
| `risks.md` | Risk register (impact / likelihood / mitigation / source) + Change History |
| `architecture.md` | C4-style system model + inline mermaid diagrams + Change History |
| `open-questions.md` | Running unknowns, each tagged to who can answer it |
| `glossary.md` | Domain terms, to kill ambiguity early |
| `diagrams/` | Mermaid source files referenced by the docs |
| `estimates/` | Estimation input tables, filled CSVs, rationale docs |
| `inbox/` | Raw dated inputs for provenance (e.g. `2026-06-27-standup.md`) |

A new engagement is scaffolded via `init-engagement`. Files are created lazily as the relevant skill first runs; `_status.md` is the workspace-detection signal.

## Skill router

| When the user… | Use |
|---|---|
| starts a new engagement | `init-engagement` skill |
| hands you vague/shady requirements | `analyzing-requirements` skill |
| hands you a meeting/conversation transcript | `distilling-transcripts` skill |
| points you at an existing codebase/system | `analyzing-systems` agent |
| asks for a sequence/flow/ER/state/C4 diagram | `diagramming` skill (mermaid only) |
| hands you a feature table to estimate | `estimating` skill |
| brings any new daily information | `drift` skill |

## Golden rules

- **Mermaid only** — never reference figma or any external diagram tool.
- **Never invent facts** — label every inference as an assumption; assumptions can be challenged, invented facts cannot.
- **Every artifact change appends a dated Change History entry** citing its `inbox/` source file.
- **Estimation never writes formula columns** — `Best case man-hours`, `Calculated man-hours`, `Worst case man-hours`, `Calculated size`, and `CONE of Uncertainty` are left blank for the user's spreadsheet to compute.
