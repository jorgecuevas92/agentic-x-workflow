# X-Workflow

Clone-then-sync installer for the X-Workflow agent assets — agents, skills, commands, and rules — plus a per-project workflow scaffold. Targets **Cursor** (default) and **Zed**.

This repository is **private**. Obtain it with SSH `git clone` using a GitHub SSH key that already has access. The installer does not handle GitHub authentication, tokens, or `gh` login.

## Prerequisites

- Git with SSH access to this private repository
- macOS or Linux: a POSIX `/bin/sh` (the installer is `#!/bin/sh`, not bash)
- Windows: PowerShell

**No other runtime dependencies.** The installer and the task bootstrap need only `/bin/sh` + `mkdir`/`date`/`sed` on POSIX, or PowerShell on Windows. Node.js is not required.

## Editors

The installer defaults to **Cursor** only, so existing behavior is unchanged. Pass `--editors` to target Zed or both:

```sh
# Cursor only (default — same as before)
sh ./install.sh --mode global --target /path/to/your/project

# Zed only
sh ./install.sh --editors zed --mode project --target /path/to/your/project

# Both, into the same target
sh ./install.sh --editors both --mode project --target /path/to/your/project
```

```powershell
.\install.ps1 -Edit zed -Mode project -Target C:\path\to\your\project
.\install.ps1 -Edit both -Mode project -Target C:\path\to\your\project
```

## Install (macOS / Linux)

The documented command below is intended to paste cleanly into **fish**, **bash**, and **zsh**. It invokes the script as a program (`sh ./install.sh`) with flags only — no env-var prefixes and no sourcing.

**Global install needs no `--target`.** You can run it straight from this repo:

```sh
git clone git@github.com:<owner>/agentic-x-workflow.git
cd agentic-x-workflow
sh ./install.sh --editors zed --mode global
```

This installs skills to `~/.agents/skills/` and deliberately writes **no** scaffold into the packaging repo. The scaffold is created on first use, in whatever project you invoke the workflow from — see [Scaffold on first use](#scaffold-on-first-use).

Project mode (writes `<project>/.cursor` / `<project>/.agents` plus a scaffold):

```sh
sh ./install.sh --editors zed --mode project --target /path/to/your/project
```

Verified paste targets: fish, bash, and zsh (script body always runs under `/bin/sh`).

## Install (Windows / PowerShell)

```powershell
git clone git@github.com:<owner>/agentic-x-workflow.git
cd agentic-x-workflow
.\install.ps1 -Mode global -Target C:\path\to\your\project
```

Project mode:

```powershell
.\install.ps1 -Mode project -Target C:\path\to\your\project
```

## What gets installed

| Layer | Global mode | Project mode |
|-------|-------------|--------------|
| Cursor agents, skills, commands, rules | `$HOME/.cursor` / `%USERPROFILE%\.cursor` | `<target>/.cursor` |
| Zed agents, skills, commands + `AGENTS.md` | `$HOME/.agents` / `%USERPROFILE%\.agents` | `<target>/.agents` |
| Workflow scaffold (`bootstrap-task.sh`, `bootstrap-task.ps1`, `state.schema.json`, `templates/`) | Always `<target>/workflows/x-workflow/` | Always `<target>/workflows/x-workflow/` |

Owned files are listed in `payload/manifest.txt`. Reinstall cleans **only** those owned paths, then recopies from `payload/`. Unrelated editor files and existing `workflows/x-workflow/tasks/` are left alone.

## Scaffold on first use

A **global** install places skills only. It does not write `workflows/x-workflow/`, because no project was named at install time — and running the installer from this repo would otherwise dump a scaffold into the packaging repo.

Instead, the `xwf-ensure-scaffold` skill runs before any workflow step:

1. It checks the **current working directory** for `workflows/x-workflow/templates/`, `bootstrap-task.sh` (or `.ps1`), and `state.schema.json`.
2. If all are present, the workflow proceeds normally.
3. If any is missing, it **creates the scaffold itself** by copying the payload bundled inside its own skill directory — no installer run, no fabricating templates, no action from you:

```sh
mkdir -p workflows/x-workflow
cp -R ~/.agents/skills/xwf-ensure-scaffold/scaffold/. workflows/x-workflow/
```

It then re-verifies and continues. It never touches an existing `workflows/x-workflow/tasks/`.

The scaffold therefore ships twice: at `payload/workflows/x-workflow/` for the installer, and inside `xwf-ensure-scaffold/scaffold/` for first-use creation. **Keep the two in sync** when you edit templates or bootstrap scripts.

To place a scaffold eagerly at install time instead, pass `--with-scaffold` with a `--target`, or use project mode.

## Zed layout notes

The Zed payload (`payload/zed/`) differs from the Cursor payload in two ways:

1. **Skills are flat.** Zed requires the skill directory name to match the frontmatter `name`, so skills install to `.agents/skills/<name>/SKILL.md` — there is no `x-workflow/` nesting level.
2. **Rules become `AGENTS.md`.** Zed has no equivalent of Cursor's `.mdc` rules, so both rule files are folded into a single `AGENTS.md` that the agent reads as project instructions.

Every Zed `SKILL.md` carries YAML frontmatter with `name` and `description`; without it Zed will not register the skill. If you add or rename a skill under `payload/zed/skills/`, keep the directory name identical to the frontmatter `name` and add a matching `zed file …` line to the manifest.

Zed discovers new skills on the **next conversation** — no reload or restart needed. Cursor requires a reload.

## Invoking the workflow in Zed

Zed has no separate custom-command mechanism for skills: the only invocation surfaces are the **slash menu** (`/`) and **@-mention**. Two skills therefore act as the workflow's command entry points, mirroring Cursor's `x-workflow` / `x-workflow-start`:

| Slash command | Equivalent Cursor command | Purpose |
|---------------|---------------------------|---------|
| `/xwf-start <task-slug> [hint]` | `x-workflow-start` | Start a new task — bootstrap the dir and run Agent 01 |
| `/xwf-workflow <command>` | `x-workflow` | Drive an existing task — `status`, `continue`, `approve`, `reject:`, `regress to` |

Both carry `disable-model-invocation: true`, so the agent will never pick them up on its own; they run only when you invoke them.

**Every skill is prefixed `xwf-`**, so the whole pack sorts together and is easy to spot in the `/` menu:

```
/xwf-start              /xwf-workflow            /xwf-ensure-scaffold
/xwf-identify-stage     /xwf-handoff-artifact   /xwf-request-context
/xwf-design-experiment  /xwf-journal-deviation   /xwf-validate-results
/xwf-write-spec-section /xwf-write-retrospective
```

In Cursor, the skills keep their existing `x-workflow` slash command; the `xwf-` prefix is cosmetic there and applies to skill names only.

## Mode switch / orphans

Installing in a new mode does **not** automatically remove owned files from the other root (Cursor or Zed). To clean the unused root’s owned files:

```sh
sh ./install.sh --mode project --target /path/to/your/project --clean-other-mode
```

```powershell
.\install.ps1 -Mode project -Target C:\path\to\your\project -CleanOtherMode
```

## Flags

**`install.sh`**

| Flag | Default | Meaning |
|------|---------|---------|
| `--mode global\|project` | `global` | Root selection for the selected editor(s) |
| `--target <dir>` | cwd in project mode; unset in global | Project destination. Optional in global mode — omit it to defer the scaffold |
| `--with-scaffold` | off | Global mode: also install the scaffold into `--target` |
| `--editors cursor\|zed\|both` | `cursor` | Which editor targets to install |
| `--package-root <dir>` | directory containing `install.sh` | Packaging repo root |
| `--clean-other-mode` | off | Remove owned files from the unused root |

**`install.ps1`**

Same semantics: `-Mode`, `-Target`, `-Edit`, `-PackageRoot`, `-CleanOtherMode`.

## After install

1. **Cursor:** reload the editor so agents, skills, commands, and rules are picked up.
   **Zed:** no reload needed — new skills appear in the next conversation. The `AGENTS.md` under `.agents/` carries the Conductor and micro-agent constraints; if you prefer them at the project root, copy or symlink it to `<project>/AGENTS.md`.
2. From the target project, bootstrap a task:

```sh
sh workflows/x-workflow/bootstrap-task.sh my-task "optional problem hint"
```

On Windows:

```powershell
.\workflows\x-workflow\bootstrap-task.ps1 my-task "optional problem hint"
```

Both create `workflows/x-workflow/tasks/<slug>/state.json` and an empty `approvals/` directory. The slug must be kebab-case (`^[a-z0-9]+(-[a-z0-9]+)*$`); an existing task is never overwritten.

## Notes

- Interrupted installs are not transactional; re-run the installer to repair.
- Do not source `install.sh` (`. ./install.sh` / `source`); always run it with `sh ./install.sh` so fish/bash/zsh all work.
- The two bootstrap scripts produce equivalent `state.json` output. If you migrate an existing task created by the old Node script, nothing changes — the schema and pipeline shape are unchanged.
