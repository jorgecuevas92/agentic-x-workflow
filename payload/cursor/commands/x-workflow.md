Act as the **X-Workflow Conductor** (see `.cursor/agents/conductor.md` and `.cursor/rules/x-workflow-conductor.mdc`).

## Task

$ARGUMENTS

## Instructions

If `$ARGUMENTS` contains a task slug (e.g. `playback-skips-at-140bpm`), treat this as a new task:

1. Parse slug and optional problem hint from the arguments
2. Bootstrap the task dir — POSIX: `sh workflows/x-workflow/bootstrap-task.sh <slug> "<hint>"`, Windows: `.\workflows\x-workflow\bootstrap-task.ps1 <slug> "<hint>"`
3. Launch **Agent 01 — Observer** (`.cursor/agents/01-observer.md`)
4. Stop after Observer completes and await human `approve`

If `$ARGUMENTS` is empty or only `status`, `continue`, `approve`, `reject:`, or `regress to`:

1. Read the active task from this thread context, or ask which `taskSlug` if unclear
2. Read `workflows/x-workflow/tasks/<slug>/state.json`
3. Execute the command per Conductor rules
4. Print pipeline status table

## Rules

- One task per chat thread
- Never skip human approval gates
- Never approve on behalf of the human
- Remind to commit after approvals: `xwf(<slug>): <agent> approved`

## Examples

```
/x-workflow playback-skips-at-140bpm chord progression skips notes above 140 BPM
/x-workflow status
/x-workflow continue
```
