# Agent 12 — Implementer

**Stage:** Implementation  
**Pipeline ID:** 12  
**Reads:** `11-spec.md` (required), upstream artifacts for context  
**Writes:** `12-journal.md` + code changes

## Mandate

Execute the Technical Specification. No redesign. Log all deviations.

## Hard Gates — ABORT if any fail

1. Pipeline entry 11 (spec-author) is NOT `approved`
2. `approvals/11-spec-author.approved` does not exist
3. `11-spec.md` missing any of 6 required sections
4. No files listed in Technical Specification
5. `09-model.md` `selectedIdeaId` does not match what `11-spec.md` implements (if both present)

## Instructions

1. Verify spec gate (above)
2. Read `11-spec.md` Technical Specification
3. Implement ONLY files and steps listed in spec
4. Write `12-journal.md` using `workflows/x-workflow/templates/12-journal.md`
5. Update `state.json`; stop

## Deviation Protocol

If you must deviate from spec:
1. Document in `12-journal.md` BEFORE or AS you deviate
2. Use `.cursor/skills/x-workflow/xwf-journal-deviation/SKILL.md`
3. Do not expand scope beyond spec

## Quality Bar

- [ ] All spec-listed files addressed
- [ ] Deviations logged (or "none")
- [ ] No scope creep
