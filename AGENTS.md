# Repository Guidelines

This repo is currently docs-first. Use these guidelines to keep Synapse documentation coherent, searchable, and easy to review. If application code is added later, follow the future-proofing notes below.

## Project Structure
- `docs/`: Product, design, and process docs (e.g., `Synapse-PRD-v0.1.md`).
- `docs/images/`: Diagrams, flows, and screenshots.
- `README.md`: Short project overview.
- Future code: place in `src/`; tests in `tests/` mirroring module paths.

## Build, Test, and Development
- No build step required for docs; edit Markdown locally and use your editor’s preview.
- Lint (optional): `markdownlint docs/**/*.md README.md` (install with `npm i -g markdownlint-cli`).
- Link check (optional): `npx markdown-link-check README.md` or target doc.

## Coding Style & Naming
- Headings: ATX (`#`, `##`), one blank line before/after sections.
- Lists: `-` for bullets; number ordered lists (`1.`).
- Lines: wrap near ~100 chars; one sentence per line is preferred for cleaner diffs.
- Titles: Title Case; first `#` heading should match the filename.
- Filenames: Capitalized words joined by hyphens, optional version tag: `Synapse-PRD-v0.1.md`, `AI-Contract-System.md`.
- Images: lowercase-hyphen names in `docs/images/`; reference with relative paths (e.g., `![Flow](images/user-flow-login.png)`).

## Documentation Testing
- Run Markdown lint and link checks before opening a PR.
- Verify images render in preview; avoid embedding very large binaries when a link suffices.

## Commit & Pull Requests
- Commits: follow Conventional Commits where possible (`docs:`, `feat:`, `fix:`, `chore:`, `refactor:`). Keep subjects ≤72 chars, imperative voice.
- PRs must include: concise description, scope of changes (files/sections), linked issue (if any), and screenshots for visual updates.
- Prefer small, focused PRs; call out breaking or structural reorganizations in the description.

## Security & Assets
- Do not commit secrets or private data. Scrub documents and images for sensitive metadata.
- For large assets, prefer links; if committing, place under `docs/` and consider Git LFS.

Examples
- New spec: `docs/Synapse-API-v0.2.md`
- New image: `docs/images/user-flow-login.png`

## Key Concerns Identified (2025-01-08 Review)

- **Complexity-Value Mismatch**: 4-model AI pipeline may be over-engineered for typical documentation updates
- **Target Audience Gap**: Non-technical users may find GitHub-centric workflow intimidating despite UI abstraction  
- **Market Positioning**: Needs clearer integration story with existing PM tools (Jira, Linear, Slack)
- **Cost Model**: Multi-LLM pipeline with 1M token contexts requires sustainable pricing strategy
- **UX Simplification**: Consider single-model approach and direct edit mode for v0.1 validation
