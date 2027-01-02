---
name: xwf-write-retrospective
description: X-Workflow pipeline step 14 procedure for writing 14-retrospective.md before task closure, capturing accomplishments, failures, process reflection, and new ideas. Use after validation is approved, as the final step before closing a task.
---

# Skill: xwf-write-retrospective

## When to Use

- Pipeline step 14, after validation approved
- Final step before task closure

## Inputs

- All task artifacts in `workflows/x-workflow/tasks/<slug>/` (`01-` through `14-` prefixed files)
- `state.json` — regression count, pipeline history
- `13-validation.md` — final verdict

## Procedure

1. Read all artifacts for context
2. Write `14-retrospective.md` using `workflows/x-workflow/templates/14-retrospective.md`
3. Capture: accomplishments, failures, process reflection, new ideas
4. Update `state.json`:
   - Pipeline entry 14: `complete`
   - Global `status: awaiting_human_approval`
5. Stop — human approves to close task

## On Final Approval (Conductor)

After human approves step 14:
- Set `status: closed`
- Set `nextAgent: null`
- Log `task_closed` in history

## Do NOT

- Close task without human approval
- Skip process reflection — this feeds workflow improvement