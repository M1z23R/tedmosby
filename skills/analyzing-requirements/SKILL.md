---
name: analyzing-requirements
description: Use when handed vague, shady, or incomplete requirements - interrogates them, separates confirmed facts from assumptions, surfaces ambiguities and risks, and writes a clarified spec with acceptance criteria.
---

# Analyzing requirements

This skill turns messy, incomplete, or contradictory requirements into a structured, sourced specification. Its central output is a clean **facts vs assumptions** split that the `drift` skill later reconciles when new information arrives. Run this whenever the user hands you a requirements doc, brief, or any statement of need — even a rough one.

## Method

1. **Save the raw input first.** Copy the unmodified input verbatim to `inbox/<DATE>-requirements.md` before touching any other doc. Provenance is non-negotiable.

2. **Read line by line and classify.** For each statement decide:
   - **Fact** — explicitly stated by the client or independently verifiable. Write it under `## Confirmed facts` in `requirements.md`, followed by `_(source: inbox/<DATE>-requirements.md)_`.
   - **Assumption** — inferred, implied, or necessary but not stated. Write it under `## Assumptions` with a brief justification. Never silently upgrade an assumption to a fact.

3. **Flag every ambiguity as an open question.** For each unclear or under-specified statement, create a row in `open-questions.md`: the question, the person or role who can answer it, and the date it was opened. Do not guess the answer; leave the question open until confirmed.

4. **Identify risks.** For every business risk (wrong scope, client misalignment, regulatory exposure) and technical risk (integration unknowns, scalability gaps, security implications) add a row to `risks.md` with Impact, Likelihood, a proposed Mitigation, and the inbox source.

5. **Derive acceptance criteria.** For each identifiable capability write one or more testable acceptance criteria under `## Acceptance criteria` in `requirements.md`. Criteria must be falsifiable ("the system shall…", "when X then Y").

6. **Capture domain terms.** Whenever a domain term is defined, disambiguated, or used in a project-specific sense, add or update its row in `glossary.md`. Recording terms here as they surface is the cheapest way to kill ambiguity early.

## Always ask

Interrogate ambiguities **one at a time** before writing any output. Do not bundle multiple questions in one message — the user needs space to think through each one. Typical question types:

- "This says users can 'manage' their profile — does that include deletion?"
- "The brief mentions 'fast response' — is there a latency budget (e.g. < 2 s)?"
- "Who is the data owner for X — the platform or the client?"

**"Just decide" escape hatch:** if the user says "just decide" (or equivalent — "go ahead", "you pick", "make a call"), proceed on best judgment and record every resolution as an assumption in `## Assumptions` with the label `[assumed — user deferred]`.

## Output

Write to these workspace docs, then append a dated `## Change History` entry to each one that was changed:

- **`requirements.md`** — populate `## Confirmed facts`, `## Assumptions`, and `## Acceptance criteria`.
- **`open-questions.md`** — add a row for every ambiguity that could not be resolved.
- **`risks.md`** — add a row for every identified risk.
- **`glossary.md`** — add or update a row for each domain term defined or disambiguated.

Change History entry format (append to the bottom of the relevant `## Change History` section):

```
### <DATE>
Source: inbox/<DATE>-requirements.md
Summary: <one line describing what changed — e.g. "Initial requirements analysis: 5 facts, 3 assumptions, 2 open questions, 2 risks">
```

## Anti-patterns

- **Do not fabricate requirements.** If something is not stated and not logically implied, do not add it. Flag it as a question instead.
- **Do not bury assumptions in prose.** Every assumption lives in the `## Assumptions` section, not scattered through narrative text.
- **Do not skip the inbox copy.** If `inbox/<DATE>-requirements.md` does not exist before you start writing, stop and create it first.
- **Do not merge facts and assumptions.** A statement that is 90% certain is still an assumption until confirmed.
- **Do not resolve open questions unilaterally** (unless the user invoked the escape hatch). Leave the row in `open-questions.md` with status "Open" until the answer is explicit.
