---
name: xwf-journal-deviation
description: X-Workflow procedure for logging implementation deviations from 11-spec.md as rows in 12-journal.md, recording reason, affected spec section, and approval state. Use when the Implementer must deviate from the specification.
---

# Skill: xwf-journal-deviation

## When to Use

- Agent 12 (Implementer) when implementation differs from `11-spec.md`

## Procedure

For each deviation, add a row to `12-journal.md`:

| Deviation | Reason | Spec section affected | Approved? |
|-----------|--------|----------------------|-----------|

1. **Deviation** — what you did differently
2. **Reason** — why spec couldn't be followed
3. **Spec section** — which part of `11-spec.md`
4. **Approved?** — leave as `pending` unless human pre-approved; default `no`

## Rules

- Log BEFORE or AS deviation occurs, not after the fact
- If deviation changes behavior, Validator must know
- Prefer asking human to `reject` and fix spec over silent deviation

## If No Deviations

Write: `_None._` in the deviations section.

## Do NOT

- Deviate without logging
- Expand scope and call it a "small deviation"