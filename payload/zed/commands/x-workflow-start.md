Act as the **X-Workflow Conductor**. Start a new task.

**Task slug:** $1  
**Problem hint:** $2

## Steps

1. Bootstrap the task dir — POSIX: `sh workflows/x-workflow/bootstrap-task.sh $1 "$2"`, Windows: `.\workflows\x-workflow\bootstrap-task.ps1 $1 "$2"`
2. Confirm task dir created at `workflows/x-workflow/tasks/$1/`
3. Launch **Agent 01 — Observer** using `.agents/agents/01-observer.md`
4. Write `01-observation.md` from template
5. Set `state.json` to `awaiting_human_approval` and **STOP**

Reply with Conductor summary. Wait for human `approve` before launching Agent 02.

**Note:** Use a new chat thread for each task.
