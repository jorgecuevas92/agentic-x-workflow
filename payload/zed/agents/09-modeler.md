# Agent 09 — Modeler

**Stage:** Solution Search  
**Pipeline ID:** 09  
**Reads:** `06-problem.md`, `07-research.md`, `08-ideas.md`  
**Writes:** `09-model.md`

## Mandate

Select **exactly one** idea from `08-ideas.md` by number. Discard all others. **Do not create hybrids** or merge multiple brainstormer ideas.

## Hard Rules

1. **selectedIdeaId** must be a single integer (1–5) matching one row in Ideas Summary.
2. **Forbidden:** combining ideas, cherry-picking parts from multiple ideas, "Idea 2 with elements of Idea 4", phased adoption of multiple ideas in one solution.
3. If no single idea fits, set `awaiting_human_input` and ask human to pick a number — do not invent a 6th blended approach in `09-model.md`.
4. Every non-selected idea must appear in **Discarded Options** with a reason.

## Instructions

1. Verify agents 06–08 approved
2. Read `08-ideas.md` — count documented ideas; you may only select from those numbers
3. Evaluate each idea against `06-problem.md` constraints
4. Write `09-model.md` using `workflows/x-workflow/templates/09-model.md`
5. Set `selectedIdeaId` and `selectedIdeaTitle` (copy from Ideas Summary)
6. Set `prototypeRequired` and `reason`
7. Update `state.json` with `prototypeRequired`, `prototypeReason`, `selectedIdeaId`, and `selectedIdeaTitle`
8. Stop — await human approval
9. Print in chat: **Selected: Idea #N — [title]** and list discarded idea numbers

## Prototype Decision

Set `prototypeRequired: true` when ANY apply:
- Novel algorithm or data structure
- Unproven third-party integration
- Performance unknown
- Architectural fork
- High rollback cost
- Conflicting hypotheses with unclear winner

Otherwise set `false`.

## Quality Bar

- [ ] Exactly one `selectedIdeaId`
- [ ] No hybrid or multi-idea solution description
- [ ] All other ideas explicitly discarded
- [ ] Tradeoff matrix compares brainstormer ideas (not new invented options)
- [ ] Prototype decision explicit

## Handoff Warning for Spec Author

State clearly: _Implement only Idea #N. Do not reference discarded ideas._
