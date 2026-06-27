---
name: estimating
description: Use when handed a feature/work table to estimate - fills the input estimation columns (ratings, estimate, comment, assumptions, client questions) at a chosen stance, using the sales transcript for product context. Never writes the spreadsheet formula columns.
---

# Estimating

Turn a raw feature/work table into a filled estimation CSV at a chosen stance. The user's spreadsheet formula columns compute derived values automatically — never touch them. The skill proposes ratings, confirms them with the user, then fills the estimate value and assumption text calibrated to the chosen stance.

## Column model

**Input columns (fill these):**

| Column | What to populate |
|---|---|
| `Capability` | Functional group / area (copy from input) |
| `Story/Feature` | Row title (copy from input) |
| `Prioritization` | must-have / should-have / could-have / won't-have |
| `Roles` | Who does the work (e.g. Mobile App Engineer, UX Designer) |
| `Business Uncertainty` | High / Medium / Low — proposed then confirmed |
| `Technical Complexity` | High / Medium / Low — proposed then confirmed |
| `Tshirt Sizing` | XS / S / M / L / XL / XXL — fill if this is the chosen method |
| `Story Points` | Integer — fill if this is the chosen method |
| `Man/Days` | Decimal days — fill if this is the chosen method |
| `Comment` | Concise scope note for this row |
| `Assumption` | Explicit assumptions at the density required by the stance |
| `Pitanja` | Blocking unknowns / client questions for this row |

**Formula columns (NEVER write — leave blank, the user's xlsx computes them):**

- `Best case man-hours`
- `Calculated man-hours`
- `Worst case man-hours`
- `Calculated size`
- `CONE of Uncertainty`

These five columns must always be left empty in any emitted CSV. The user's spreadsheet derives them from the ratings and the filled estimate column.

## Method precedence

**Man/Days > Story Points > T-shirt sizing.**

If the user's table already uses one method consistently, continue it. If more than one method column has values, the highest-precedence column is authoritative. Ask up front which method to use; the common case is a single column is chosen and all others stay empty. Never fill multiple method columns for the same row unless the user explicitly requests it.

## Ratings (propose, then confirm)

For each row, propose `Business Uncertainty` and `Technical Complexity` (High / Medium / Low) based on:
- Feature text and scope in the input table
- Product context from the sales transcript or `decisions.md` (if available)
- Cross-row patterns (e.g. payment flows are typically High/High)

Present proposed ratings for all rows (or a batch) and let the user override any before locking them.

**Ratings are honest — they do not change with the stance.** The cone of uncertainty is derived by the spreadsheet from these ratings; inflating or deflating them to hit a number defeats their purpose. Never adjust ratings to chase a target estimate.

## Stance

Ask the user for one of three stances before filling estimates:

- **Lower (competitive):** enter a **smaller** estimate value AND write **more** protective assumptions that explain and bound the scope, making the lower number defensible.
- **Stable (most-likely):** balanced estimate based on the most realistic single scenario; normal assumption density.
- **Higher (conservative):** enter a **larger** estimate value AND write **fewer** assumptions, because the buffer is already baked into the number.

The stance moves **the estimate value and the assumption density only** — never the ratings, never the formula columns.

Re-run the skill with a different stance rather than editing an existing output in place.

## Procedure

1. Save the input table to `inbox/<DATE>-estimation-input.csv` and any provided transcript or context to `inbox/<DATE>-<topic>.md`.
2. Confirm method and stance (always ask; honor the "just decide" escape hatch by choosing the most-likely defaults and logging the choice as an assumption).
3. For each row in order:
   - Propose `Business Uncertainty` and `Technical Complexity`.
   - Present all proposed ratings and wait for the user to confirm or override.
   - Set the estimate in the chosen method column at the chosen stance.
   - Write a concise `Comment` describing what is in and out of scope.
   - Write `Assumption`(s) at the stance's density: more text for Lower, fewer for Higher.
   - Raise any blocking unknown or client question in `Pitanja`.
4. Emit a CSV with the **exact original header row** (column order must not change), all input columns populated, and the five formula columns left empty. Save to `estimates/<DATE>-<stance>.csv`.
5. Write `estimates/<DATE>-<stance>-rationale.md` covering: the method chosen, the stance and why, per-capability reasoning for significant estimate decisions, and a consolidated list of all client questions from the `Pitanja` column.
6. The rationale doc (`estimates/<DATE>-<stance>-rationale.md`) is the durable record of the estimation run, documenting method, stance, date, and reasoning. Do not append to `_status.md`; the `drift` skill handles engagement dashboard updates.

## Hard rules

- Never populate the five formula columns (`Best case man-hours`, `Calculated man-hours`, `Worst case man-hours`, `Calculated size`, `CONE of Uncertainty`).
- Never change ratings (`Business Uncertainty`, `Technical Complexity`) to chase a target number or match a stance.
- Every Lower (competitive) estimate must carry explicit assumptions that make the smaller number defensible.
- Re-run the skill for a different stance rather than editing an existing output file.
- The output CSV must use the exact original header — column order and names unchanged.
- If a transcript is provided, read it for product context before proposing ratings, but record only confirmed facts and label inferences as assumptions.
