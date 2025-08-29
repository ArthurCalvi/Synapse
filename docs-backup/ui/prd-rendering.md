## PRD.md Usage, Template, and Rendering

### Purpose
The PRD complements `contract.md` with detailed requirements. `contract.md` remains concise and actionable; PRD captures full context, user stories, and acceptance criteria. Tasks in `contract.md` link to PRD anchors.

### Recommended Location
- `PRD.md` at repo root or under `docs/PRD.md`.

### Template
- Frontmatter (YAML): `title`, `version`, `last_updated`, `owners[]`, `repo`, `toc: true`
- Sections (stable anchors):
  1. `overview`
  2. `goals`
  3. `non-goals`
  4. `personas`
  5. `user-stories`
  6. `functional-requirements`
  7. `non-functional-requirements`
  8. `acceptance-criteria`
  9. `dependencies`
  10. `open-questions`

Example skeleton
```markdown
---
title: Project PRD
version: 1.0
last_updated: 2025-08-09
owners:
  - github: acalvi
repo: owner/repo
toc: true
---

## Overview {#overview}
...

## Goals {#goals}
...

## Non-Goals {#non-goals}
...

## Personas {#personas}
...

## User Stories {#user-stories}
- As a ..., I want ... so that ...

## Functional Requirements {#functional-requirements}
...

## Non-Functional Requirements {#non-functional-requirements}
...

## Acceptance Criteria {#acceptance-criteria}
- Scenario: ...

## Dependencies {#dependencies}
...

## Open Questions {#open-questions}
...
```

### Links from `contract.md`
- In the Tasks table `Description` cell, include short text + link to a PRD anchor, e.g., `See PRD § Functional Requirements (#functional-requirements)`.
- Keep descriptions one line; move detail to PRD.

### Timeline Semantics
- PRD serves as the canonical source for acceptance criteria and due dates referenced by `status.md` tasks.
- When a task lists a `Due` date in `status.md`, that date governs the end of the task bar in the dashboard timeline. Updates to due dates in PRD (via linked acceptance criteria or schedule notes) should be mirrored to `status.md` during alignment.

### Rendering in React
- Same stack as contract: `react-markdown` + `remark-gfm`, `remark-frontmatter`, `remark-slug`, `rehype-sanitize`.
- Optional: callouts using GFM blockquotes; syntax highlighting for code.
- ToC generated from headings; deep-linkable anchors; smooth scroll.

### Update Rules
- GFM only; no raw HTML.
- Anchors are stable; sections can expand but IDs must not change.
- PRD is primarily human-edited in MVP; Synapse can display diffs and highlights but does not auto-write PRD.


