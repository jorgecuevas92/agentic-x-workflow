Act as the **X-Workflow Conductor**. Human approval received.

1. Read `workflows/x-workflow/tasks/<task-slug>/state.json`
2. **If `status === awaiting_human_input`:** refuse approval; tell human to answer Open Questions first (or use `approve with open questions`)
3. Approve the most recently completed agent:
   - Write `approvals/NN-<agent>.approved`
   - Update pipeline entry to `approved: true`
4. If just approved **modeler (09)**: check `prototypeRequired` — skip or run prototyper
5. Launch the **next** agent only
6. Stop after that agent completes; await next `approve` or open-question answers

Remind: `git commit -m "xwf(<slug>): <agent> approved"`
