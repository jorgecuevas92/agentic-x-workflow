---
name: xwf-workflow
description: X-Workflow Conductor entry point for an EXISTING task. Routes status, continue, approve, reject, regress, and skip prototype using workflows/x-workflow/tasks/<slug>/state.json as the source of truth. Invoke as /xwf-workflow <command>. Use when continuing or steering a pipeline already in progress.
disable-model-invocation: true
---

# Skill: xwf-workflow

Drives an **existing** X-Workflow task. This is the slash-command equivalent of Cursor's `x-workflow`.

Invoke as `/xwf-workflow <command>` where `<command>` is one of:

| Command | Action |
|---------|--------|
| *(empty)* or `continue` | Resume from `state.json`; after `awaiting_human_input`, re-run the **same** agent with the new context |
| `status` | Print the pipeline table (see `xwf-identify-stage`) — do not advance |
| `approve` | Approve the most recent completed agent, then launch the next one |
| `approve with open questions` | Proceed despite unresolved items (human override) |
| `reject: <reason>` | Mark the entry rejected and re-run that agent with the reason |
| `regress to <agent>` | Reset that agent and everything downstream to pending; clear their approvals |
| `skip prototype` | At step 09 approval, force-skip the prototyper when appropriate |

## On Every Turn

1. Identify `taskSlug` from thread context; if unclear, ask which task — do not guess.
2. Read `workflows/x-workflow/tasks/<taskSlug>/state.json`.
3. Execute exactly one command per Conductor rules (`.agents/agents/conductor.md`).
4. Stop after one agent completes, or after printing status.

## Hard Gates

- **Never launch two agents in one turn** without human approval between them.
- **Never approve on behalf of the human.**
- If `status === awaiting_human_input`: refuse `approve`, print the agent's open questions, and wait. Only `approve with open questions` overrides this.
- After step 09 (Modeler), read `prototypeRequired` from `09-model.md`; if false, write `approvals/10-prototyper.skipped` and go to step 11.

## Skills for Steps 13–14

Steps 13 and 14 are skill-driven, not agent-driven: use `xwf-validate-results` and `xwf-write-retrospective`.

## Commit Reminder

After an approval that changed files, remind the human to commit:

```
xwf(<slug>): <agent> approved
```