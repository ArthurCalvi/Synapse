## Status Rendering & Template (v1)

### Template
- Frontmatter (YAML):
  - `title`, `version`, `last_updated`, `owners[]`, `repo`, `status_path`, `prd_path`, `toc`, `sections[]`
- Sections (fixed IDs and order):
  1. `vision`
  2. `current-state`
  3. `tasks`
  4. `decisions`
  5. `risks`
  6. `alignment-summary`
  7. `changelog`
- Each section uses a stable anchor: `## Title {#id}`
- Tasks are a table with immutable headers: `ID | Title | Owner | Due | Status | Description`
  - Status enum: `Backlog | In progress | Blocked | Done`
  - Description: one line; include inline tags like `#ux #api/auth` at the end
- Changelog grouped by date headings (`### YYYY-MM-DD`) with items per author

Example frontmatter + sections
```markdown
---
title: Project Status
version: 1.0
last_updated: 2025-08-09
owners:
  - github: acalvi
repo: owner/repo
status_path: status.md
prd_path: docs/PRD.md
toc: true
sections: [vision, current-state, tasks, decisions, risks, alignment-summary, changelog]
---

## Vision {#vision}
...

## Current State {#current-state}
...

## Tasks {#tasks}
| ID | Title | Owner | Due | Status | Description |
| --- | --- | --- | --- | --- | --- |
| T-001 | Define App permissions | @acalvi | 2025-08-15 | In progress | Map minimal GitHub App perms #security #github/app |

## Decisions {#decisions}
- [2025-08-09] ... #decisions/access

## Risks {#risks}
- ... #risk/perf

## Alignment Summary {#alignment-summary}
...

## Changelog {#changelog}
### 2025-08-09
- @acalvi: Added GitHub access model (commit abc123)
```

### Tagging (Obsidian-style)
- Inline tags anywhere: `#tag`, nested with `/`, e.g., `#api/auth`
- Rules: lowercase; prefer nouns; ≤ 3 tags per item/paragraph
- Parser extracts tags from: task descriptions, headings, bullet lines

### Rendering in React
- `react-markdown` + `remark-gfm`, `remark-frontmatter`, `remark-slug`, `rehype-sanitize`
- ToC on the left; smooth section navigation; accessible contrast
- Reader Mode: toggle hides highlights/diff chrome

### Highlights, Diffs, ACKs
- Inline highlights color-coded per author; hover for details; click for side diff
- Diff toggle for unified/side-by-side
- Acknowledgements: per-section in MVP

### Update Rules (Validator)
- GFM only; no raw HTML
- Section IDs/order immutable
- Tasks table headers immutable; rows must include all columns; unique `ID`
- Changelog append-only, grouped by date
- Edits via Claude Sonnet 4 `text_edit`; server validates invariants before commit

### Timeline Semantics (for Dashboard)
- Task start on timeline: the first date the task appears in `## Tasks {#tasks}` (derived from the entry's first commit date to `status.md` or earliest date in the changelog referencing the task ID).
- Task end on timeline: the task's `Due` date in the Tasks table. If no due date is present, the task is placed in the "No date" bucket at the beginning of the current scale.
- Parallel tasks: tasks that overlap within the same project render in stacked lanes per time column. Lane count is computed from concurrent tasks; rendering is purely visual and does not affect task state.
- Assignees: the `Owner` column initial(s) are used for timeline chips.

### Failure Modes
- Missing anchors/sections → show warning and offer auto-repair of anchors
- Large diffs → suggest diff view


