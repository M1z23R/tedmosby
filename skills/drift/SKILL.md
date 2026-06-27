---
name: drift
description: Use when new daily information arrives for an existing engagement - reconciles it across all living docs, computing what is newly confirmed, contradicted, or obsolete, and updating each affected document with a sourced changelog entry.
---

# Drift — reconcile new information

Turn daily churn into controlled, sourced evolution. When new information arrives — a follow-up email, a revised spec, a post-meeting note, a changed constraint — drift folds it across all living docs so nothing goes stale silently.

## Method

1. Save the new input to `inbox/<DATE>-<topic>.md`.
2. Read the new input alongside all current living docs (`requirements.md`, `decisions.md`, `risks.md`, `architecture.md`, `open-questions.md`, `glossary.md`) to build a full picture of the current state.
3. Compute the **delta**, classifying each item from the new input into one of:
   - **Newly confirmed** — an existing assumption is now backed by a stated fact.
   - **Contradicts a prior assumption or fact** — new information conflicts with something already recorded.
   - **Now obsolete** — a previously open question is answered, a risk has been retired, or a decision has been superseded.
   - **New open question** — something in the new input raises an uncertainty not previously tracked.
4. **Always ask:** walk the user through each ambiguous or contradicting delta one at a time before applying any change. Do not batch them. Escape hatch: if the user says "just decide" (or similar), proceed on best judgment and log each resolution as a labeled assumption in the relevant doc.
5. Apply edits via the owning skill for each affected doc:
   - Requirement-level facts or assumptions → `analyzing-requirements` skill.
   - Decisions and action items → `distilling-transcripts` skill.
   - Architecture changes or stale diagrams → `diagramming` skill.
   - Estimation adjustments → `estimating` skill.
6. Append a dated `## Change History` entry to every touched doc, citing the inbox source by filename.
7. Update `_status.md`: bump "Last drift" to today's date, recount open questions, and flag any diagrams or risk entries that went stale as a result of this drift run.

## Contradiction handling

When new information contradicts a recorded fact or assumption, never silently overwrite. Show the conflict clearly:

- **Old:** the existing recorded value.
- **New:** what the incoming information states.

Ask the user which is correct (or whether both are partially true). Record the resolution in the `## Change History` of the affected doc, citing both the old value and the new value so the change is fully traceable.

## Output summary

After all edits are applied, print a short delta report:

- **Confirmed:** how many assumptions were upgraded to facts, with a one-line summary.
- **Changed:** how many facts or decisions were updated, with a one-line summary per change.
- **Obsoleted:** how many items (risks, questions, decisions) were retired.
- **New questions:** how many new open questions were added.
- **Docs touched:** list every file that received a `## Change History` entry this run.
