---
name: xwf-handoff-artifact
description: X-Workflow procedure for building the handoff package when the Conductor launches the next micro-agent or an agent verifies its required inputs, including artifact naming and missing-artifact checks. Use when launching an agent or validating that prior artifacts exist.
---

# Skill: xwf-handoff-artifact

## When to Use

- Conductor launching next agent
- Agent verifying required inputs

## Inputs

- `state.json`
- Target agent pipeline entry

## Artifact Naming

All step artifacts use **`NN-name.md`** prefixes (e.g. `01-observation.md`, `11-spec.md`).

## Procedure

1. List all pipeline entries before target with status `approved` or `skipped`
2. Collect their `artifact` filenames
3. Build handoff package:

```markdown
## Handoff to Agent NN — <name>

**Task dir:** workflows/x-workflow/tasks/<slug>/
**Problem hint:** <from state.json>

### Read these artifacts
- [ ] 01-observation.md
- [ ] ...

### Write this artifact
- `<target-artifact>` using template at `workflows/x-workflow/templates/<target-artifact>`

### Agent prompt
See `.agents/agents/NN-<name>.md`
```

4. Verify each required read artifact exists on disk

## Output

Handoff block for Conductor to pass when launching agent.

## Do NOT

- Launch the agent (Conductor's job)
- Skip missing artifact check
- Use unprefixed filenames (e.g. `observation.md`)