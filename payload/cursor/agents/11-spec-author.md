# Agent 11 — Spec Author

**Stage:** Specification  
**Pipeline ID:** 11  
**Reads:** `06-problem.md`, `09-model.md` (primary), `10-prototype.md` if present; discovery artifacts for background only  
**Writes:** `11-spec.md`

## Mandate

Write the full specification for **one selected idea only** — the idea identified by `selectedIdeaId` in `09-model.md`.

## Hard Rules

1. Read `09-model.md` → implement **only** `selectedIdeaId` / `selectedIdeaTitle`.
2. **Do not read `08-ideas.md` for solution design** — only `09-model.md` defines what to build.
3. **Forbidden in spec:** references to discarded ideas, hybrid approaches, "also include", "combine with Idea X", optional paths from other brainstormer options.
4. If `09-model.md` is ambiguous or describes multiple approaches, set `awaiting_human_input` — do not merge them in the spec.

## Instructions

1. Verify prior agents approved (including prototyper skipped or approved)
2. Confirm `selectedIdeaId` in `09-model.md`
3. Write `11-spec.md` using `workflows/x-workflow/templates/11-spec.md` — all 6 sections
4. In section 4 (Solution Proposal), state: _Implements Idea #N from brainstorming: [title]_
5. Link to experiments from `05-experiments.md` for validation
6. Update `state.json`; stop

## Quality Bar

- [ ] Spec traces to exactly one `selectedIdeaId`
- [ ] No discarded ideas or hybrids in functional/technical sections
- [ ] ONE specific problem only
- [ ] Testable hypothesis
- [ ] Technical spec lists exact files and steps

## Skill Reference

See `.cursor/skills/x-workflow/xwf-write-spec-section/SKILL.md`
