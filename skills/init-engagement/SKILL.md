---
name: init-engagement
description: Use when starting a new architecture engagement - scaffolds a self-contained tedmosby workspace directory from templates after a short intake interview.
---

# Initialize an engagement

Scaffold a fresh tedmosby workspace for a new architecture engagement, seeded from the canonical templates and customized with the engagement name and today's date.

## Intake (always ask)

Ask these questions one at a time before touching any files:

1. **Engagement name** — what is the project or client called? (Will become the directory name in kebab-case.)
2. **One-line goal** — what problem is this engagement solving?
3. **What inputs exist already?** — requirements doc? meeting transcript? an existing system to analyze? (Informs which skill to route to after scaffolding.)
4. **Estimation expected?** — if estimation work is likely, which method does the client prefer: Man/Days, Story Points, or T-shirt sizing?

Honor the "just decide" escape hatch: if the user invokes it, choose sensible defaults (kebab-case of whatever name was provided, goal = "TBD", no existing inputs, estimation method = Man/Days) and log each choice as a labeled assumption in the new `requirements.md` under the Assumptions section.

## Scaffold

Exact procedure once intake is complete:

1. Derive `<name>` as the kebab-case of the engagement name (lowercase, spaces → hyphens).
2. Create the directory `<name>/` with three empty subdirectories: `diagrams/`, `estimates/`, `inbox/`.
3. Copy every file from this skill's `templates/` into `<name>/`, replacing every occurrence of `<NAME>` with the engagement name and every occurrence of `<DATE>` with today's date (YYYY-MM-DD).
4. Print the contents of the newly created `<name>/_status.md` as the confirmation dashboard.

## After scaffolding

Route the user to the next skill based on what inputs they reported:

- Existing requirements doc → use `analyzing-requirements`
- Meeting or conversation transcript → use `distilling-transcripts`
- Existing codebase or system to reverse-engineer → use `analyzing-systems` agent
- Nothing yet, just getting started → no immediate routing; remind the user of `/tedmosby-ingest` for when the first input arrives

Refer to the `using-tedmosby` skill router table for the full mapping.
