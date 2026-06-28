---
name: distilling-transcripts
description: Use when handed a meeting or conversation transcript - extracts decisions, action items, constraints, and new open questions, attributing who said what, and writes them to the engagement decision log.
---

# Distilling transcripts

This skill turns raw meeting or conversation transcripts into structured, attributed engagement artifacts. Unprocessed transcripts are a liability — they contain noise, tangents, and ambiguous statements alongside genuine decisions. This skill separates signal from noise, attributes everything to a speaker, and routes each item to the correct workspace doc.

## Method

1. **Save the raw transcript first.** Copy the unmodified transcript verbatim to `inbox/<DATE>-<topic>.md` (e.g. `inbox/2026-06-27-kickoff.md`) before any analysis. The inbox file is the source of truth for provenance.

2. **Extract and classify into five lists:**
   - **Decisions** — something that was explicitly agreed upon, chosen, or resolved. Record who decided (or "team consensus"). Include the context that led to the decision and the consequences discussed.
   - **Action items** — a commitment to do something after the meeting. Record the owner and, if stated, a deadline.
   - **Constraints** — hard limits stated by anyone in the conversation: technical constraints (tech stack mandates, integration requirements), business constraints (budget, timeline, regulatory), or timeline constraints.
   - **Open questions** — anything asked but not answered, tabled for later, or where disagreement remained unresolved.
   - **Requirement-affecting facts** — statements that add, change, or narrow what the system must do. These are not decisions but raw input that belongs in `requirements.md` via `analyzing-requirements`.

3. **Distinguish firm decisions from thinking out loud.** A remark like "maybe we could use Kafka" is not a decision. When a statement is ambiguous — no clear agreement, no explicit resolution — mark it as an open question rather than a decision. If needed, quote the ambiguous text and ask the user to confirm.

## Always ask

Before writing decisions to `decisions.md`, confirm any that read as ambiguous one at a time. Typical confirmation:

- "At line 34 Alice says 'let's go with PostgreSQL' and Bob doesn't object — record this as a decision or leave it open?"
- "The deadline 'before end of quarter' was mentioned but not agreed on — treat as a constraint or an open question?"

**"Just decide" escape hatch:** if the user says "just decide" (or equivalent), proceed on best judgment and record each disputed classification as a labeled assumption in the most relevant workspace doc — `decisions.md` for decision-classification disputes, `open-questions.md` otherwise — with the label `[assumed — user deferred]`.

## Output

Write to these workspace docs and append a dated `## Change History` entry to each one touched:

- **`decisions.md`** — append each decision in the ADR-lite format:
  ```
  ### <DATE> — <Decision title> (attributed to: <Person/Team>)
  **Context:** <Why this came up>
  **Decision:** <What was decided>
  **Consequences:** <What this implies going forward>
  ```
- **Action items** — append to `decisions.md` under a dedicated `## Action items` block, one per line with owner, what, and deadline if stated. Include in the dated Change History entry.
- **Constraints** — record each constraint in `decisions.md` as supporting context for the related decision, and flag them to the user: "These constraints are inputs for `estimating` and `drift` skills — reference `decisions.md` when using those skills."
- **`open-questions.md`** — add a row for each unresolved question or ambiguous statement, with the speaker as the "Who can answer" hint if they were the one asking.
- **Requirement-affecting facts** — do not write these to `requirements.md` directly. Flag them to the user with a clear note: "These facts affect requirements — route them to `analyzing-requirements` to update `requirements.md` with the proper fact/assumption split."
- **`glossary.md`** — add or update a row for any domain term the conversation defines or disambiguates, so jargon is captured as it surfaces.

Change History entry format (append to the bottom of the relevant `## Change History` section):

```
### <DATE>
Source: inbox/<DATE>-<topic>.md
Summary: <one line — e.g. "Kickoff distillation: 3 decisions, 2 action items, 1 constraint, 2 open questions, 1 requirement fact flagged">
```

## Cross-links

- **Requirement-level facts** extracted from a transcript belong in `requirements.md` and must go through the `analyzing-requirements` skill to get the proper fact/assumption classification and acceptance criteria treatment. Do not short-circuit this.
- **Product context** captured here (constraints, decisions, scoped features) can inform the `estimating` skill — tell the user to reference `decisions.md` when running an estimation.
- When a decision is later contradicted, the `drift` skill handles the reconciliation — it shows the old decision vs the new input and asks before overwriting.
