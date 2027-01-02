---
name: xwf-request-context
description: X-Workflow procedure for asking the human for missing context instead of guessing, covering trigger conditions, awaiting_human_input state transitions, and question quality. Use when a required artifact input is missing, ambiguous, or unverifiable.
---

# Skill: xwf-request-context

## When to Use

- Any X-Workflow agent lacks concrete data to complete its artifact
- Before filling template sections with guessed content

## Trigger Conditions

Ask the human when ANY apply:

- Required prior artifact is missing or empty
- Reproduction cannot be verified in codebase or by running the app
- Metrics, versions, or environment details are unknown
- Human intent is ambiguous (multiple interpretations)
- Evidence contradicts the problem hint

## Procedure

1. **Do not** mark pipeline entry as `complete`
2. Set `state.json` → `status: awaiting_human_input`
3. Post **Context Required** block with numbered, specific questions
4. For each question, state **why** it is needed (template section / decision blocked)
5. List **Already verified** facts with sources
6. Wait for human response + `continue`
7. Incorporate answers with attribution (`source: human input` vs `source: path/to/file`)
8. Then complete artifact — if `## Open Questions` is `_None._`, set `awaiting_human_approval`; otherwise set `awaiting_human_input` and request answers

## Open Questions at Step End

When the artifact is written but uncertainties remain:

1. List them under `## Open Questions` in the artifact (numbered)
2. Set `status: awaiting_human_input`
3. Ask the human explicitly:

```markdown
## Open Questions — Please Answer

1. **<question>** — blocks: <downstream step/section>
```

4. After answers: move to `## Resolved Questions`, clear open list, then `awaiting_human_approval`

## Question Quality

**Bad:** "Can you tell me more about the bug?"  
**Good:** "At what BPM does chord skipping start — 120, 140, or other? Needed for `05-experiments.md` pass criteria."

## Do NOT

- Use placeholder text like "TBD" or "likely causes" as if factual
- Proceed because the template has empty sections
- Assume default environment (browser, OS, tempo) without confirmation