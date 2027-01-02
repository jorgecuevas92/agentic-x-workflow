---
name: xwf-design-experiment
description: X-Workflow pipeline step 05 checklist for writing falsifiable experiments in 05-experiments.md, with pass criteria, hypothesis links, and replicable protocols. Use when designing experiments or reviewing an experiment document.
---

# Skill: xwf-design-experiment

## When to Use

- Agent 05 (Experiment Designer) writing `05-experiments.md`

## Inputs

- `04-hypotheses.md`
- `03-analysis.md`

## Checklist

Each experiment must have:

- [ ] **ID** (EXP-N) linked to hypothesis (H?)
- [ ] **Hypothesis under test** — exact sentence from `04-hypotheses.md`
- [ ] **Protocol** — numbered steps anyone can follow
- [ ] **Expected if true** — observable outcome
- [ ] **Expected if false** — different observable outcome
- [ ] **Pass criteria** — unambiguous yes/no
- [ ] **Tools/environment** — versions, browsers, BPM, etc.

## Template

Use `workflows/x-workflow/templates/05-experiments.md`

## Quality Bar

Experiments must be **falsifiable**. If pass criteria is subjective, define measurable thresholds.

## Do NOT

- Design experiments that require production deployment to test (prefer local/spike)
- Combine multiple hypotheses in one experiment without clarity