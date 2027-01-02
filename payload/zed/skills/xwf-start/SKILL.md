---
name: xwf-start
description: X-Workflow entry point that starts a NEW task. Bootstrap the task directory and launch Agent 01 (Observer), then stop for human approval. Invoke as /xwf-start <task-slug> [problem hint]. Use when the human wants to begin a new pipeline task in this project.
disable-model-invocation: true
---

# Skill: xwf-start

Starts a **new** X-Workflow task. This is the slash-command equivalent of Cursor's `x-workflow-start`.

Invoke as `/xwf-start <task-slug> [optional problem hint]`.

## Before Anything Else — Scaffold Readiness

Resolve paths against the **current working directory**, not this skill's location. A global install places skills only, so the scaffold may be absent here.

Run the `xwf-ensure-scaffold` skill first. It creates the scaffold itself by copying the payload that ships inside its own directory — no installer run and no action from you is needed. Only if that payload is missing does it fall back to asking the human.

Never fabricate template files. Never treat the packaging repo as the target when you are already inside it.

## Steps

1. Derive `taskSlug` from the arguments. It must be kebab-case (`^[a-z0-9]+(-[a-z0-9]+)*$`). If absent, ask — do not invent one.
2. Bootstrap the task directory:

   POSIX:

   ```sh
   sh workflows/x-workflow/bootstrap-task.sh <slug> "<hint>"
   ```

   Windows:

   ```powershell
   .\workflows\x-workflow\bootstrap-task.ps1 <slug> "<hint>"
   ```

3. Confirm `workflows/x-workflow/tasks/<slug>/` exists with `state.json` and an empty `approvals/`.
4. Launch **Agent 01 — Observer** using `.agents/agents/01-observer.md`, writing `01-observation.md` from the template.
5. Set `state.json` to `status: awaiting_human_approval` and **STOP**.

Reply with the Conductor summary. Wait for human `approve` before launching Agent 02.

## Rules

- One task per chat thread; the `taskSlug` is fixed once set.
- Never overwrite an existing task directory.
- If Observer cannot reproduce or verify anything, set `status: awaiting_human_input` and ask instead of guessing.