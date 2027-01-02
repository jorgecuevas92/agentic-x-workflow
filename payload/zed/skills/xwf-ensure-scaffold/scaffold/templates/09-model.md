# Model

**Task:** {{taskSlug}}  
**Agent:** Modeler (09)  
**Date:** {{date}}

> **Exactly one idea from `08-ideas.md`.** No hybrids. Spec and implementation follow this choice only.

## Selection (required)

- **selectedIdeaId:** (integer 1–5 — must match Ideas Summary in `08-ideas.md`)
- **selectedIdeaTitle:** (copy title from Ideas Summary)
- **Rationale:** (why this single idea wins over the others)

## Tradeoff Matrix

Compare brainstormer ideas from `08-ideas.md` only — do not add new options.

| Criterion | Idea 1 | Idea 2 | Idea 3 | Idea 4 | Idea 5 |
|-----------|--------|--------|--------|--------|--------|
| Fits constraints | | | | | |
| Complexity | | | | | |
| Risk | | | | | |
| Time to implement | | | | | |

_Omit columns for ideas not present in `08-ideas.md`._

## Discarded Options

Every non-selected idea from `08-ideas.md` must be listed.

| Idea # | Title | Reason discarded |
|--------|-------|------------------|
| | | |

## Constraint Fit

How the **selected idea only** satisfies each constraint from `06-problem.md`.

## Prototype Decision

- **prototypeRequired:** true | false
- **reason:** (one sentence — required)
- **unknowns:** (list big unknowns; empty if prototypeRequired is false)

## Black Box View

Single selected approach only.

```mermaid
flowchart LR
  Input[Input] --> Solution[Selected Solution — Idea N]
  Solution --> Output[Output]
  Solution --> External[External Systems]
```

## Risks

| Risk | Mitigation |
|------|------------|
| | |

## Handoff to Spec Author

- **Implement only Idea #N:** (repeat selectedIdeaId and title)
- **Do not implement:** (list discarded idea numbers)
- Other notes:

## Open Questions

List anything still unknown. Write `_None._` if nothing is unresolved.

-

## Resolved Questions

| Question | Answer | Source |
|----------|--------|--------|
| | | |
