# tedmosby — the architect

**Status:** Design approved · **Date:** 2026-06-27 · **Owner:** Dimitrije

A Claude Code plugin that gives a technical architect a repeatable workflow for turning messy
inputs (vague requirements, meeting transcripts, existing systems, estimation tables) into
clear, sourced, continuously-maintained architecture artifacts.

---

## 1. Purpose & spine

The framework's spine is **a method that drives toward artifacts**: every skill enforces good
architectural reasoning *and* leaves behind a concrete deliverable. Thinking and output are
inseparable — interrogating requirements produces a clarified spec; analyzing a system produces
a model and a risk register; distilling a transcript produces a decision log.

The framework is built around a **living engagement workspace**: a single self-contained
directory per project that accumulates understanding over time. New information arrives daily
(meetings, clarifications, discoveries); the framework folds it in through a **drift** operation,
keeping every artifact current and every change sourced.

### Operating posture

- **Always ask by default.** The framework interrogates the user with pointed, one-at-a-time
  questions before producing anything.
- **Escape hatch.** At any point the user can say "just decide" (or similar). The framework then
  proceeds on best judgment and records every choice as an explicitly labeled **assumption** in
  the relevant document, so it can be challenged later.
- The mode is chosen per task, not globally.

---

## 2. Workspace model

### Scope

**One self-contained directory per engagement/project.** Its inputs, artifacts, diagrams,
estimates, and history all live together. A new engagement = a new directory created via
`init-engagement`.

### History model

**Living markdown docs with in-document changelogs.** Each living artifact carries a
`## Change History` section. New information appends a dated entry (what changed + the source file
in `inbox/`) and updates the body. Human-readable, diffable by eye, no git literacy required.

### Layout

```
<engagement>/
  _status.md          # dashboard: phase, open-questions count, last drift date, doc index
  requirements.md     # facts | assumptions | acceptance criteria + Change History
  decisions.md        # ADR-lite log (context -> decision -> consequences) + Change History
  risks.md            # risk register (impact / likelihood / mitigation) + Change History
  architecture.md     # C4-ish system model + inline mermaid + Change History
  open-questions.md   # running unknowns, each tagged to who can answer it
  glossary.md         # domain terms, to kill ambiguity early
  diagrams/           # mermaid + sequence diagram sources, referenced by the docs
  estimates/          # estimation input tables, filled CSVs, rationale docs
  inbox/              # raw dated inputs for provenance, e.g. 2026-06-27-standup.md
```

Not every file must exist from day one; `init-engagement` seeds `_status.md` and the docs
relevant to how the engagement starts. Files are created lazily as the relevant skill first runs.

---

## 3. Skills & agents

| Name | Type | Purpose | Produces |
|---|---|---|---|
| `using-tedmosby` | skill | Orientation / entry point. Explains the workspace, the always-ask + escape-hatch posture, and how the skills relate. Loaded by the SessionStart hook. | — |
| `init-engagement` | skill | Interviews the user for the basics and scaffolds a new workspace directory. | the folder + seeded `_status.md` |
| `analyzing-requirements` | skill | Take shady/vague requirements; interrogate; separate facts vs assumptions; surface ambiguities; flag risks; define acceptance criteria. | `requirements.md`, `open-questions.md`, `risks.md` |
| `distilling-transcripts` | skill | Ingest a meeting/conversation transcript; extract decisions, action items, constraints, and new open questions. | `decisions.md`, `open-questions.md` (+ copy in `inbox/`) |
| `analyzing-systems` | **agent** | Read-only sweep of an existing codebase/system: architecture, dependencies, boundaries, data flows, tech debt & risks. | `architecture.md` + findings (feeds `risks.md`) |
| `diagramming` | skill | Generate and maintain **mermaid** diagrams (sequence, flow, ER, state, C4) and keep them consistent with the docs. | inline mermaid + sources in `diagrams/` |
| `estimating` | skill | Turn a feature table into filled estimation input columns. See §4. | filled CSV (input columns only) + rationale/questions doc in `estimates/` |
| `drift` | skill | The recurring reconciliation operation. See §5. | targeted edits across all docs + dated Change History entries |

### Skill cross-referencing

Skills reference each other the way superpowers skills do. For example: `distilling-transcripts`
and `analyzing-requirements` both append to `open-questions.md`; `drift` invokes whichever skill
owns the doc it needs to update; `estimating` can pull product context from a transcript already
distilled into `decisions.md`.

---

## 4. Estimation skill (detail)

### Inputs

- A feature table provided as **CSV** (rows = stories/features; may already contain
  Capability / Story / Prioritization / Roles).
- Optionally, a **sales transcript** (or other context) for product knowledge the architect
  relies on.

### Column model

The reference sheet has two kinds of columns:

**Input columns — the framework fills these:**
`Capability`, `Story/Feature`, `Prioritization`, `Roles`, `Business Uncertainty`,
`Technical Complexity`, `Tshirt Sizing`, `Story Points`, `Man/Days`, `Comment`, `Assumption`,
`Pitanja` (client questions).

**Formula columns — the framework NEVER writes these** (they are Excel formulas that recompute
from the inputs): `Best case man-hours`, `Calculated man-hours`, `Worst case man-hours`,
`Calculated size`, `CONE of Uncertainty`.

### Estimation method & precedence

Three estimation methods, with precedence **Man/Days > Story Points > T-shirt sizing**: if
multiple are set, the highest-precedence one is authoritative. The user may also choose to use a
single column. The hour conversions and cone derivation live in the user's spreadsheet formulas
and are out of scope for the framework.

### Ratings

The framework **proposes** `Business Uncertainty` and `Technical Complexity` per row (from the
feature text + any provided transcript) and the **user confirms / overrides** them, consistent
with the always-ask posture. The cone is then computed by the user's sheet from these ratings.

### Stance: Lower / Stable / Higher

The user picks a stance up front. The stance moves the **estimate value** and the **assumption
density**; the ratings stay honest (they reflect reality, not the stance):

- **Lower (competitive):** smaller estimate value + **more** protective assumptions to justify it.
- **Stable (most-likely):** balanced estimate + normal assumptions.
- **Higher (conservative):** larger estimate value + **fewer** assumptions (buffer baked in).

### Output

One **paste-ready CSV** containing only the input columns, ready to drop into the user's xlsx so
the formula columns recompute, plus a short **rationale/questions document** in `estimates/`. To
get a different stance, the user re-runs the skill.

---

## 5. The drift mechanic

`drift` is what turns daily meeting churn into controlled, sourced evolution instead of doc rot.
When new information lands, `drift`:

1. Reads the new input (from `inbox/`) plus all current living docs.
2. Computes a **delta**: what is newly confirmed, what contradicts a prior assumption, what is now
   obsolete, and what new questions opened.
3. **Always-ask:** walks the user through ambiguous deltas one at a time. (Escape hatch: the user
   says "just decide" and each choice is logged as an assumption.)
4. Applies edits to the affected docs and appends dated `Change History` entries citing the
   `inbox/` source file.
5. Updates `_status.md` and flags any diagrams or risks that went stale as a result.

---

## 6. Commands & hook

### Slash commands (prefix `tedmosby-`)

- `/tedmosby-init` — start a new engagement (invokes `init-engagement`)
- `/tedmosby-ingest <file|paste>` — drop new info into `inbox/` and route it to the right skill
- `/tedmosby-drift` — reconcile the latest input across all docs (invokes `drift`)
- `/tedmosby-status` — print the `_status.md` dashboard
- `/tedmosby-estimate <table>` — run the estimation skill
- `/tedmosby-diagram <thing>` — generate/update a mermaid diagram

### SessionStart hook

If the current working directory is a tedmosby workspace (detected by the presence of
`_status.md`), the hook loads `using-tedmosby` and injects the current `_status.md` contents so
every session resumes with full engagement context.

---

## 7. Plugin structure

Mirrors the superpowers plugin layout:

```
tedmosby/
  .claude-plugin/
    plugin.json
    marketplace.json
  skills/
    using-tedmosby/
    init-engagement/
    analyzing-requirements/
    distilling-transcripts/
    diagramming/
    estimating/
    drift/
  agents/
    analyzing-systems/        # the read-only system-analysis agent
  commands/                   # the /tedmosby-* slash commands
  hooks/
    hooks.json                # SessionStart hook
```

Each skill is a directory with a `SKILL.md` (frontmatter `name` + `description`, then the
method). Skills are kept small and single-purpose, and cross-reference each other by name.

---

## 8. Non-goals (YAGNI)

- **No git-based or event-log history** — living docs + changelogs only.
- **No figma / external diagram tooling** — mermaid only.
- **No autonomous orchestrator** that chains workflows end-to-end — the user stays in the loop;
  `drift` is the only multi-doc operation.
- **No global/cross-project brain** — one self-contained directory per engagement.
- **No writing of estimation formula columns** — input columns only.
- **No payments, scheduling, or anything outside the architect's analysis/estimation/diagramming
  loop.**

---

## 9. Success criteria

- A new engagement can be scaffolded in one command and resumed in any later session with full
  context (via the hook).
- Vague requirements, a transcript, or an existing codebase can each be turned into the correct
  artifact by the matching skill, with facts and assumptions clearly separated.
- A daily piece of new information can be folded into every affected doc via one `drift` run,
  with a sourced changelog entry and refreshed `_status.md`.
- An estimation table + sales transcript yields a paste-ready CSV at a chosen stance, with
  honest ratings, justified assumptions, and client questions — without touching formula columns.
- All diagrams are mermaid and stay consistent with the docs they illustrate.
