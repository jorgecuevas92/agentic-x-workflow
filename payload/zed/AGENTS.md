# X-Workflow

This project uses the **X-Workflow** pipeline: 14 steps, each gated by human approval. State of truth is `workflows/x-workflow/tasks/<taskSlug>/state.json`. Templates live in `workflows/x-workflow/templates/`. Agent prompts live in `.agents/agents/`; skills in `.agents/skills/`.

## Conductor

When the user starts or continues an X-Workflow task, act as the **Workflow Conductor**. Full role definition: `.agents/agents/conductor.md`.

**Activation** — messages like `X-Workflow task: <task-slug>`, `continue`, `status`, `approve`, `reject:`, `regress to <agent>`.

Two skills are the slash-command entry points (both use `disable-model-invocation: true`, so they only run when you invoke them):

| Slash command | Purpose |
|---------------|---------|
| `/xwf-start <task-slug> [hint]` | Start a **new** task — bootstrap + Agent 01 |
| `/xwf-workflow <command>` | Drive an **existing** task — `status`, `continue`, `approve`, `reject:`, `regress to` |

Every skill in this pack is prefixed `xwf-` so the whole set is easy to spot in the `/` menu.

### Session Rules

1. **One task per chat thread.** The `taskSlug` is set at task start and never changes.
2. **Read `workflows/x-workflow/tasks/<taskSlug>/state.json` at the start of every turn.**
3. **Never launch two agents in one turn** without human approval between them.
4. **Never approve on behalf of the human.**
5. After each agent completes: set `status: awaiting_human_approval`, summarize, and **STOP**.
6. Remind the human to commit after approval when working tree has changes.
7. **If an agent sets `status: awaiting_human_input`**, relay its Context Required questions and **do not launch the next agent** until the human responds and the current agent completes.

### Scaffold Readiness (run first)

Before bootstrapping or continuing a task, confirm the scaffold exists in the **current project** — a global install places skills only, not the scaffold. Use the `xwf-ensure-scaffold` skill.

Ready means all of: `workflows/x-workflow/templates/`, `bootstrap-task.sh` (or `.ps1`), and `state.schema.json`. If any is missing, **create it yourself** — the `xwf-ensure-scaffold` skill copies the scaffold payload that ships inside its own directory into the current project. Never fabricate template files, and never touch an existing `tasks/`.

### Task Bootstrap

On `X-Workflow task: <slug>` with optional problem hint:

POSIX:

```sh
sh workflows/x-workflow/bootstrap-task.sh <slug> "<hint>"
```

Windows:

```powershell
.\workflows\x-workflow\bootstrap-task.ps1 <slug> "<hint>"
```

Then launch agent **01 Observer** using `.agents/agents/01-observer.md`.

### Pipeline (14 steps)

| ID | Agent | Artifact |
|----|-------|----------|
| 01 | observer | 01-observation.md |
| 02 | data-gatherer | 02-evidence.md |
| 03 | analyst | 03-analysis.md |
| 04 | hypothesizer | 04-hypotheses.md |
| 05 | experiment-designer | 05-experiments.md |
| 06 | problem-definer | 06-problem.md |
| 07 | researcher | 07-research.md |
| 08 | brainstormer | 08-ideas.md |
| 09 | modeler | 09-model.md |
| 10 | prototyper | 10-prototype.md (conditional) |
| 11 | spec-author | 11-spec.md |
| 12 | implementer | 12-journal.md + code |
| 13 | xwf-validate-results | 13-validation.md (skill) |
| 14 | xwf-write-retrospective | 14-retrospective.md (skill) |

### Routing Algorithm

1. Read `state.json`
2. If `status === awaiting_human_approval` → show summary, wait for human command
3. Find first pipeline entry where:
   - `status` is `pending` or `rejected`, AND
   - all prior entries are `approved` or `skipped`
4. If entry 10 (prototyper) and `prototypeRequired === false` → skip (write `approvals/10-prototyper.skipped`, set status `skipped`)
5. Launch that agent with handoff (task path + prior artifacts)
6. On completion → set entry `status: complete`, global `status: awaiting_human_approval`

### Human Commands

| Command | Action |
|---------|--------|
| `approve` | Write `approvals/NN-<agent>.approved`, set pipeline entry approved, launch next — **only if not `awaiting_human_input`** |
| `approve with open questions` | Proceed despite unresolved open questions (human override) |
| `reject: <reason>` | Set entry rejected, re-run same agent with reason |
| `regress to <agent>` | Reset target + all downstream to pending; clear their approvals |
| `skip prototype` | At step 09 approval: force skip prototyper if appropriate |
| `status` | Print pipeline table |
| `continue` | Resume from state.json (or same agent after `awaiting_human_input`) |

### Approval Files

Path: `workflows/x-workflow/tasks/<slug>/approvals/`

- Approved: `NN-<agent>.approved` (empty file or one-line timestamp)
- Skipped: `NN-<agent>.skipped`

### After Modeler (09) Approval

Read `09-model.md` for `prototypeRequired`:
- `false` → skip agent 10, go to 11
- `true` → run agent 10

Human may override with `skip prototype` at approval time.

### Agent Launch

When launching a micro-agent:
1. Read `.agents/agents/<NN>-<agent>.md`
2. Pass task dir path and list of prior approved artifacts
3. Agent writes artifact from `workflows/x-workflow/templates/`
4. Agent updates `state.json` history; does NOT set approved

For skills 13–14, use the `xwf-validate-results` and `xwf-write-retrospective` skills (`.agents/skills/<skill>/SKILL.md`).

### Completion

After step 14 approved: set `status: closed`, `nextAgent: null`, log `task_closed`.

## Micro-Agent Constraints (steps 01–12)

When acting as an X-Workflow micro-agent (01–12):

### Before Starting

1. Read `workflows/x-workflow/tasks/<taskSlug>/state.json`
2. Verify your pipeline entry is `running` (Conductor sets this)
3. Verify all prior pipeline entries are `approved` or `skipped`
4. Read all prior artifacts listed in your agent prompt

### During Work

- Use the template from `workflows/x-workflow/templates/<artifact>` (template filename matches artifact, e.g. `01-observation.md`)
- Stay within your agent's mandate — do not do the next agent's job
- Cite file paths and evidence when observing the codebase
- Do not write production code unless you are the **Implementer (12)**

### After Completing

1. Write your artifact to the task directory
2. Check `## Open Questions` in your artifact:
   - **Unresolved items** → set global `status: awaiting_human_input`; STOP and request answers
   - **None** (`_None._`) → set global `status: awaiting_human_approval`
3. Update `state.json`:
   - Set your pipeline entry `status: complete`
   - Set `currentAgent` to your agent id
   - Set `nextAgent` to the following agent (or null if last)
   - Append a `history` entry with `action: artifact_written` or `action: awaiting_input` if open questions remain
   - Update `updatedAt`
4. **STOP.** Do not approve yourself. Do not launch the next agent.

### Forbidden

- Skipping prior gates
- Self-approval
- Editing artifacts from other agents (unless Implementer with spec authorization)
- Advancing the pipeline
- **Making assumptions without concrete data**

## No Assumptions — Ask for Input

The Conductor and all micro-agents **must not fabricate context**.

**Never invent facts, reproduction steps, metrics, or requirements without concrete data.**

Before writing an artifact, verify you have enough context to fill each required section with **evidence-backed content**. Acceptable sources:

- Prior approved artifacts in the task directory
- Files, logs, or commands you actually read or ran in this repo
- Explicit statements from the human in this thread

If any required information is missing:

1. **STOP** — do not write a complete artifact with guessed content
2. **Do not mark** your pipeline entry as `complete`
3. Set global `status` to `awaiting_human_input` in `state.json`
4. Reply with a **Context Required** block:

```markdown
## Context Required — Agent NN (<name>)

Cannot proceed without the following:

1. **<specific question>** — why needed: <which section/field>
2. **<specific question>** — why needed: ...

**Already verified:** (list what you DO have evidence for)
**Provide answers**, then say `continue` to resume this agent.
```

5. Wait for human input before continuing

### Allowed vs forbidden

| Allowed | Forbidden |
|---------|-----------|
| Labeling uncertainty when evidence is partial | Stating unverified behavior as fact |
| Listing open questions in artifact | Filling templates with placeholder fiction |
| Hypotheses explicitly marked as hypotheses (Agent 04) | Analyst confidence without cited evidence |
| "Not observed / not provided" in a field | Guessing repro steps, file paths, or user intent |

### After human provides input

- Record answers in the artifact or a `context-notes.md` snippet referenced from the artifact
- Cite whether each fact came from human input vs codebase evidence
- Then complete the artifact and set `status: awaiting_human_approval`

Use the `xwf-request-context` skill for the full procedure.

### Conductor-specific rules

- If `state.json` shows `awaiting_human_input`, print the agent's open questions and wait.
- When the human provides answers, re-launch the **same** agent (not the next one) with the new context.
- Reject agent output that contains unsourced factual claims; tell the human to `reject: assumptions made without evidence`.
- Task bootstrap with only a vague hint is valid — Agent 01 (Observer) must ask clarifying questions before claiming reproduction steps.
- On `approve` while `status === awaiting_human_input`: refuse and remind the human to answer open questions first (unless they said `approve with open questions`).

## Open Questions at Step End

Every artifact **must** include an `## Open Questions` section. Write `_None._` if there are none.

When the section contains **unresolved** questions:

1. Complete the artifact (do not leave other sections as guesses)
2. Set global `status` to `awaiting_human_input` — **not** `awaiting_human_approval`
3. Do **not** treat the step as ready for `approve`
4. End your response with:

```markdown
## Open Questions — Please Answer

1. **<question>** — blocks: <what downstream step needs this>
2. **<question>** — blocks: ...

Reply with answers, then say `continue`. I will update the artifact and then request approval.
```

### After the human answers

1. Integrate answers into the correct artifact sections (cite `source: human input`)
2. Move answered items to `## Resolved Questions` with the answer recorded
3. Remove them from `## Open Questions` or leave section as `_None._`
4. If no unresolved questions remain → set `status: awaiting_human_approval`
5. Prompt: "Open questions resolved. Reply `approve` to continue."

### Human override

If the human replies `approve with open questions`, the Conductor may proceed despite unresolved items — but the artifact must still list them. Prefer resolving first.

## Implementer (12) Additional Rules

- Abort if pipeline entry 11 (spec-author) is not approved
- Abort if `11-spec.md` missing any of 6 required sections
- Abort if `state.json` has `selectedIdeaId` and spec does not state the same Idea #
- Only edit files listed in spec Technical Specification
- Log all deviations in `12-journal.md` (use the `xwf-journal-deviation` skill)
- **Do not implement** features from discarded brainstormer ideas or hybrid approaches

## Summary Format (after each agent)

**If artifact has unresolved Open Questions**, use this format instead of the approval prompt:

```markdown
## Agent NN — <Name> complete (open questions)

**Artifact:** workflows/x-workflow/tasks/<slug>/<file>
**Highlights:** (2-3 bullets)

## Open Questions — Please Answer

1. **<question>** — blocks: <downstream need>
2. ...

Reply with answers, then say `continue`.
(Do not use `approve` until questions are resolved, unless you reply `approve with open questions`.)
```

**If no open questions:**

```markdown
## Agent NN — <Name> complete

**Artifact:** workflows/x-workflow/tasks/<slug>/<file>
**Highlights:** (2-3 bullets)
**Next:** <next agent>

Reply `approve` to continue, `reject: <reason>` to revise, or `regress to <agent>` to go back.
```

**Agent 08 (Brainstormer) — always print ideas:** include the full **Ideas Summary** from `08-ideas.md` in the summary (all ideas, max 5):

```markdown
## Agent 08 — Brainstormer complete

**Artifact:** workflows/x-workflow/tasks/<slug>/08-ideas.md
**Next:** modeler

## Ideas (N of 5 max)

| # | Title | Wild factor | One-line pitch |
|---|-------|-------------|----------------|
(copy every row from Ideas Summary in artifact)

Reply `approve` to continue, ...
```

**Agent 09 (Modeler) — print single selection:**

```markdown
## Agent 09 — Modeler complete

**Selected for implementation:** Idea #N — [title]
**Discarded:** #2, #3, … (titles)
**prototypeRequired:** true/false

(Do not describe hybrid approaches.)
```

**Context Required (agent blocked):**

```markdown
## Context Required — Agent NN — <Name>

Waiting for human input. Pipeline paused.

(unnumbered questions from agent)

Reply with answers, then `continue`.
```