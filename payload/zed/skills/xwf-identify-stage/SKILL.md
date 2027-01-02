---
name: xwf-identify-stage
description: X-Workflow procedure for reporting pipeline position and status from workflows/x-workflow/tasks/<slug>/state.json as a markdown table, identifying the current step, next step, and blockers. Use when asked for status or to continue the workflow.
---

# Skill: xwf-identify-stage

## When to Use

- Conductor or human says `status` or `continue`
- Any agent needs to confirm pipeline position

## Inputs

- `workflows/x-workflow/tasks/<taskSlug>/state.json`

## Procedure

1. Read `state.json`
2. Build pipeline table:

| ID | Agent | Status | Approved | Artifact |
|----|-------|--------|----------|----------|

3. Identify:
   - **Current:** entry with `running` or last `complete` awaiting approval
   - **Next:** first `pending` where all prior are `approved` or `skipped`
   - **Blockers:** any `rejected` entries

4. Report global `status`, `prototypeRequired`, regression count

## Output

Markdown status table printed to chat. No file written.

## Do NOT

- Advance the pipeline
- Approve entries