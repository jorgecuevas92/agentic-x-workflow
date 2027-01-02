---
name: xwf-write-spec-section
description: X-Workflow pipeline step 11 procedure for writing 11-spec.md implementing only the selectedIdeaId from 09-model.md, with six required sections and a pre-submit checklist. Use when authoring or reviewing a specification document.
---

# Skill: xwf-write-spec-section

## When to Use

- Agent 11 (Spec Author) writing `11-spec.md`

## Single-Idea Rule

The spec implements **only** the idea in `09-model.md`:

- `selectedIdeaId` (integer)
- `selectedIdeaTitle` (string)

**Do not** pull content from `08-ideas.md` or discarded options. If the model is unclear, ask the human — do not merge ideas.

## Required Sections

| # | Section | Content |
|---|---------|---------|
| 1 | Problem | One sentence from `06-problem.md` |
| 2 | Background | Discovery + why Idea #N was selected |
| 3 | Hypothesis | Testable if/then/because for **this idea only** |
| 4 | Solution Proposal | Black-box for **selected idea only**; state Idea #N |
| 5 | Functional Specification | States, flows, APIs, UX |
| 6 | Technical Specification | Files, steps, algorithms |

## Checklist Before Submitting

- [ ] Section 4 names `selectedIdeaId` and title from `09-model.md`
- [ ] No references to discarded idea numbers
- [ ] No hybrid / "also implement" language
- [ ] Section 6 lists every file to modify
- [ ] Experiments from `05-experiments.md` linked in section 6

## Template

`workflows/x-workflow/templates/11-spec.md`

## Do NOT

- Solve multiple problems in one spec
- Combine brainstormer ideas into one solution
- Leave Technical Specification vague ("refactor as needed")