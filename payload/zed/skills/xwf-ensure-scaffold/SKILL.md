---
name: xwf-ensure-scaffold
description: X-Workflow readiness check that verifies the workflow scaffold exists in the current project and creates it if missing, by copying the scaffold from the installed skill assets. Run this before any other X-Workflow step when starting or continuing a task, especially after a global install where no target project was specified. Use when workflows/x-workflow/ is absent or incomplete.
---

# Skill: xwf-ensure-scaffold

## Why This Exists

A **global** install puts skills in `~/.agents/skills/` (or `~/.cursor/skills/`) but does **not** write the scaffold, because no target project was named at install time. The scaffold is therefore created lazily, on first use, in whatever project you invoke the workflow from — **by this skill itself**, not by re-running the installer.

The scaffold payload ships inside the installed skill directory, so the files are already on disk. Creating it here is a plain copy: no network, no Node.js, no installer, no guesswork about template contents.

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

## If Not Ready — Scaffold It Yourself

### Step 1 — Locate the scaffold payload

The scaffold ships inside this skill's own directory as `scaffold/`. Find it relative to **this SKILL.md file**, not the working project:

| Install | Payload location |
|---------|------------------|
| Zed (global) | `~/.agents/skills/xwf-ensure-scaffold/scaffold/` |
| Zed (project) | `<project>/.agents/skills/xwf-ensure-scaffold/scaffold/` |
| Cursor (global) | `~/.cursor/skills/x-workflow/xwf-ensure-scaffold/scaffold/` |
| Cursor (project) | `<project>/.cursor/skills/x-workflow/xwf-ensure-scaffold/scaffold/` |

Confirm the payload exists before copying:

```sh
ls ~/.agents/skills/xwf-ensure-scaffold/scaffold/
```

Expected contents: `bootstrap-task.sh`, `bootstrap-task.ps1`, `state.schema.json`, `templates/` (14 files).

If that directory is **missing**, the install is broken or predates this layout — see "Fallback" below.

### Step 2 — Copy it into the project

Create the destination and copy. Never write into `tasks/`.

POSIX:

```sh
mkdir -p workflows/x-workflow
cp -R ~/.agents/skills/xwf-ensure-scaffold/scaffold/. workflows/x-workflow/
```

Windows (PowerShell):

```powershell
New-Item -ItemType Directory -Path 'workflows\x-workflow' -Force | Out-Null
Copy-Item -Path "$env:USERPROFILE\.cursor\skills\x-workflow\xwf-ensure-scaffold\scaffold\*" `
          -Destination 'workflows\x-workflow\' -Recurse -Force
```

Use the payload path matching your editor and install mode from the table above.

### Step 3 — Verify, then continue

Re-run the readiness check. All four items must now exist:

```sh
ls workflows/x-workflow/
ls workflows/x-workflow/templates/ | wc -l
```

Expect `14` templates plus the three top-level files. If verification fails, stop and report what is missing — do not proceed into the pipeline against a partial scaffold.

## Fallback — Payload Missing

Only if Step 1 finds no `scaffold/` directory next to this skill:

1. Do **not** hand-write or invent template files. Templates are authored content; recreating them by guesswork violates the No Assumptions policy.
2. Tell the human the installed assets are incomplete and offer the installer as the repair path:

```sh
sh /path/to/agentic-x-workflow/install.sh --editors zed --mode global
```

3. Stop until they respond.

## Never Overwrite Existing Tasks

`workflows/x-workflow/tasks/` holds live task state. Never delete, move, or scaffold over it. The copy in Step 2 targets `templates/` and three top-level files only — it never touches `tasks/`. If `workflows/x-workflow/tasks/` already exists while the rest of the scaffold is missing, copy the payload anyway (it does not contain a `tasks/` directory) and leave the existing tasks untouched.

## Reporting

When you scaffold on first use, tell the human plainly what you did:

```markdown
This project had no X-Workflow scaffold yet (global install places skills only).
I created it at workflows/x-workflow/ from the installed skill assets:
14 templates, bootstrap-task.sh/.ps1, state.schema.json. Existing tasks/ left untouched.
```

Then continue with the requested workflow step. No action is required from the human.

## Do NOT

- Ask the human to run the installer when the scaffold payload is present — copy it yourself
- Resolve the destination relative to the skill directory instead of the working project
- Fabricate template contents, or edit copied templates
- Touch `workflows/x-workflow/tasks/`
- Scaffold over a complete existing scaffold (re-check readiness first)