---
name: xwf-ensure-scaffold
description: X-Workflow readiness check that verifies the workflow scaffold exists in the current project and creates it if missing. Run this before any other X-Workflow step when starting or continuing a task, especially after a global install where no target project was specified. Use when workflows/x-workflow/ is absent or incomplete.
---

# Skill: xwf-ensure-scaffold

## Why This Exists

A **global** install puts skills in `~/.agents/skills/` (or `~/.cursor/skills/`) but does **not** write the scaffold, because no target project was named at install time. The scaffold is therefore created lazily, on first use, in whatever project you invoke the workflow from.

## When to Use

- Before starting or continuing any X-Workflow task
- Whenever `workflows/x-workflow/` is missing from the current project
- After a global install, when this is the first run in a new project

## Readiness Check

Resolve the scaffold relative to the **current working directory**, not the skill's own location. Required layout:

```
<project>/workflows/x-workflow/
├── bootstrap-task.sh          (or bootstrap-task.ps1 on Windows)
├── state.schema.json
├── templates/                 01-observation.md … 14-retrospective.md
└── tasks/                     created per task; never scaffolded over
```

**Ready** when all of these exist:

1. `workflows/x-workflow/templates/` directory
2. At least one template file, e.g. `workflows/x-workflow/templates/01-observation.md`
3. `workflows/x-workflow/bootstrap-task.sh` (POSIX) or `bootstrap-task.ps1` (Windows)
4. `workflows/x-workflow/state.schema.json`

If all four are present → proceed with the requested workflow step. Nothing to do.

## If Not Ready — Scaffold It

Copy the scaffold from the installed editor assets into the current project:

| Editor | Scaffold source |
|--------|-----------------|
| Zed (global) | `~/.agents/` does **not** hold the scaffold — see "Re-run the installer" below |
| Cursor (project mode) | `<target>/.cursor` has no scaffold either — same rule |

The scaffold ships with the **packaging repo**, so when it is missing:

1. Ask the human to re-run the installer against this project:

```sh
sh <path-to-agentic-x-workflow>/install.sh --mode project --target .
```

   or, keeping assets global while adding a scaffold here:

```sh
sh <path-to-agentic-x-workflow>/install.sh --editors both --mode global --target . --with-scaffold
```

2. Do **not** invent or hand-write template files. Templates are authored content; recreating them by guesswork violates the No Assumptions policy.
3. After scaffolding, re-run this check and continue.

## Never Overwrite Existing Tasks

`workflows/x-workflow/tasks/` holds live task state. Never delete, move, or scaffold over it. The installer already guards this — it refuses to install into `tasks/`.

## Reporting

When you scaffold on first use, tell the human plainly:

```markdown
This project did not have the X-Workflow scaffold yet (global install only placed skills).
Install the scaffold with:

    sh <path-to-agentic-x-workflow>/install.sh --mode project --target .

Then say `continue`.
```

## Do NOT

- Assume the scaffold exists because skills are installed — they are separate
- Resolve paths relative to the skill directory instead of the working project
- Fabricate template contents
- Touch `workflows/x-workflow/tasks/`