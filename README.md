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

```sh
git clone git@github.com:<owner>/agentic-x-workflow.git
cd agentic-x-workflow
sh ./install.sh --mode global --target /path/to/your/project
```

Project-mode Cursor artifacts (writes `<project>/.cursor` instead of `~/.cursor`):

```sh
sh ./install.sh --mode project --target /path/to/your/project
```

If you already cloned the repo and your shell is inside it, with the target as the current directory:

```sh
sh ./install.sh --mode global --target .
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

## Zed layout notes

The Zed payload (`payload/zed/`) differs from the Cursor payload in two ways:

1. **Skills are flat.** Zed requires the skill directory name to match the frontmatter `name`, so skills install to `.agents/skills/<name>/SKILL.md` — there is no `x-workflow/` nesting level.
2. **Rules become `AGENTS.md`.** Zed has no equivalent of Cursor's `.mdc` rules, so both rule files are folded into a single `AGENTS.md` that the agent reads as project instructions.

Every Zed `SKILL.md` carries YAML frontmatter with `name` and `description`; without it Zed will not register the skill. If you add or rename a skill under `payload/zed/skills/`, keep the directory name identical to the frontmatter `name` and add a matching `zed file …` line to the manifest.

Zed discovers new skills on the **next conversation** — no reload or restart needed. Cursor requires a reload.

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
| `--target <dir>` | current working directory | Scaffold destination; also project-mode `.cursor` / `.agents` parent |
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
