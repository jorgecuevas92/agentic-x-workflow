---
name: xwf-validate-results
description: X-Workflow pipeline step 13 procedure for re-running experiments from 05-experiments.md, testing constraints from 06-problem.md, and writing 13-validation.md with a PASS/PARTIAL/FAIL verdict. Use after the Implementer is approved to verify results.
---

# Skill: xwf-validate-results

## When to Use

- Pipeline step 13, after Implementer approved
- Invoked by Conductor

## Inputs

- `05-experiments.md` — discovery experiments to re-run
- `11-spec.md` — hypothesis and testing requirements
- `06-problem.md` — constraints
- `12-journal.md` — implementation notes
- Working codebase

## Procedure

1. Read hypothesis from `11-spec.md` section 3
2. Re-run each experiment from `05-experiments.md`
3. Test each constraint from `06-problem.md`
4. Write `13-validation.md` using `workflows/x-workflow/templates/13-validation.md`
5. Set verdict: PASS / PARTIAL / FAIL
6. Update `state.json`; set `awaiting_human_approval`

## Pass Criteria

- All linked experiments pass
- All must-have constraints pass
- Hypothesis supported by evidence

## On FAIL

Recommend regression target in `13-validation.md` (e.g. `regress to experiment-designer` or `regress to spec-author`).

## Do NOT

- Approve yourself
- Skip experiments because "we already tested during dev"