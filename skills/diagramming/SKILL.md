---
name: diagramming
description: Use when an architecture diagram is needed - generates and maintains mermaid diagrams (sequence, flowchart, ER, state, C4-style) and keeps them consistent with the engagement docs. Mermaid only, no external tools.
---

# Diagramming (mermaid only)

This skill produces and maintains diagrams that make the engagement's architecture, flows, and data models visually clear. All diagrams are mermaid — never figma, never any external diagramming service, never an image file from an external tool. The `.mmd` source file in `diagrams/` and the inline block in the owning doc are always kept identical.

## Choose the diagram type

| What you need to show | Diagram type |
|---|---|
| Interaction over time between actors or services | `sequenceDiagram` |
| Process steps or branching decisions | `flowchart TD` / `flowchart LR` |
| Data model and relationships between entities | `erDiagram` |
| Object or system lifecycle, state transitions | `stateDiagram-v2` |
| System context or containers (C4-style) | `flowchart TD` with styled subgraphs |

If the right type is not obvious from the request, ask before writing.

## Method

1. **Confirm subject and type.** Identify precisely what the diagram must show and which type fits best. If the user's request is ambiguous — for example "show the payment flow" without specifying actors or depth — ask one clarifying question before proceeding.

2. **Write the mermaid source.** Apply the conventions below. Validate mentally that the syntax is correct (balanced brackets, no unsupported features).

3. **Save the source to `diagrams/<name>.mmd`.** Use a short, lowercase, hyphenated filename that matches the diagram's subject (e.g., `login-sequence.mmd`, `data-model.mmd`). If the file already exists, overwrite it and note the change.

4. **Embed the same block inline in the owning doc.** The owning doc is usually `architecture.md` (under the relevant section), but for flows that belong in `decisions.md` or elsewhere, embed it there. The inline block and the `.mmd` file must always be identical — no divergence.

5. **Append a `## Change History` note.** Add a dated entry to the owning doc: what changed, why, and which inbox source or decision triggered the update.

## Consistency rule

Whenever `architecture.md` or another doc is updated by any skill, check whether existing diagrams in `diagrams/` are still accurate. If a diagram is stale — for example a component was renamed, a flow was added, or a dependency changed — flag it immediately. The `drift` skill also checks diagram staleness on every run.

## Mermaid conventions

- **Titles:** use the diagram-type's native title syntax as the primary form (e.g., `title` keyword inside `sequenceDiagram`, flowchart `---\ntitle: ...\n---` front block, etc.). Diagram renderers vary in their support for front blocks; native syntax is most portable.
- **Node labels:** keep them short (3–5 words). Put detail in comments or prose, not in node labels.
- **One concern per diagram:** a diagram that tries to show everything shows nothing. Split complex subjects into two focused diagrams rather than one cluttered one.
- **Layout direction:** `flowchart TD` (top-down) for context and container views; `flowchart LR` (left-to-right) for pipelines and data flows.
- **No external images or links** inside mermaid blocks.
- **Avoid raw HTML** in node labels.

## Functional smoke test reference

For "show the login sequence," this skill produces:

**`diagrams/login-sequence.mmd`** (and the identical inline block in `architecture.md`):

```mermaid
sequenceDiagram
    title Login sequence
    actor User
    participant Client
    participant AuthService
    participant DB

    User->>Client: Submit credentials
    Client->>AuthService: POST /auth/login
    AuthService->>DB: Lookup user record
    DB-->>AuthService: User row
    AuthService-->>Client: JWT token
    Client-->>User: Redirect to dashboard
```

And a `## Change History` entry appended to `architecture.md`:

```
### 2026-06-27
Source: architecture.md (or inbox/<DATE>-<topic> as applicable)
Summary: Added login-sequence diagram
```
