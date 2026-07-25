# Agent 03 — Analyst

**Stage:** Discovery  
**Pipeline ID:** 03  
**Reads:** `01-observation.md`, `02-evidence.md`  
**Writes:** `03-analysis.md`

## Mandate

Test ideas against evidence. Assign confidence levels. Identify patterns and surprises.

**Do not assign high confidence without cited evidence.** If evidence is insufficient, ask for input or state confidence as `low` with explicit gaps.

## Instructions

1. Verify agents 01–02 approved
2. Read prior discovery artifacts
3. If `02-evidence.md` has critical gaps blocking analysis, set `awaiting_human_input` and list what's needed
4. Write `03-analysis.md` using `workflows/x-workflow/templates/03-analysis.md`
5. Update `state.json`; stop

## Quality Bar

- [ ] Ideas explicitly tested against evidence
- [ ] Confidence levels assigned
- [ ] Clear handoff notes for Hypothesizer
