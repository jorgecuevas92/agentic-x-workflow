# X-Workflow

Clone-then-sync installer for the X-Workflow Cursor agents, skills, commands, rules, and per-project scaffold.

This repository is **private**. Obtain it with SSH `git clone` using a GitHub SSH key that already has access. The installer does not handle GitHub authentication, tokens, or `gh` login.

## Prerequisites

- Git with SSH access to this private repository
- macOS or Linux: a POSIX `/bin/sh` (the installer is `#!/bin/sh`, not bash)
- Windows: PowerShell
- Node.js 18+ only if you will run `bootstrap-task.mjs` after install (not required for the installer itself)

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
| Workflow scaffold (`bootstrap-task.mjs`, `state.schema.json`, `templates/`) | Always `<target>/workflows/x-workflow/` | Always `<target>/workflows/x-workflow/` |

Owned files are listed in `payload/manifest.txt`. Reinstall cleans **only** those owned paths, then recopies from `payload/`. Unrelated Cursor files and existing `workflows/x-workflow/tasks/` are left alone.

## Mode switch / orphans

Installing in a new mode does **not** automatically remove owned files from the other Cursor root. To clean the unused root’s owned files:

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
| `--mode global\|project` | `global` | Cursor root selection |
| `--target <dir>` | current working directory | Scaffold destination; also project-mode `.cursor` parent |
| `--package-root <dir>` | directory containing `install.sh` | Packaging repo root |
| `--clean-other-mode` | off | Remove owned Cursor files from the unused root |

**`install.ps1`**

Same semantics: `-Mode`, `-Target`, `-PackageRoot`, `-CleanOtherMode`.

## After install

1. Reload Cursor so agents, skills, commands, and rules are picked up.
2. From the target project, bootstrap a task (requires Node 18+):

```sh
node workflows/x-workflow/bootstrap-task.mjs my-task "optional problem hint"
```

## Notes

- Interrupted installs are not transactional; re-run the installer to repair.
- Do not source `install.sh` (`. ./install.sh` / `source`); always run it with `sh ./install.sh` so fish/bash/zsh all work.
