# Repository Guidelines

## MVP + Investor Deck Context

This repo serves two parallel goals:
- Build the MVP documentation that the product and team will actually use day‑to‑day.
- Assemble materials for the investor deck and diligence (clear narrative, traction, ICP, roadmap).

Practical guidance:
- Docs-first remains the default. Keep artifacts under `docs/` so they are portable and AI-friendly.
- Deck assets: prefer links when possible. If committing, place under `docs/` (or `docs/deck/`) and consider Git LFS.
- Create decision-ready docs: PRD, Status, ICP, Pricing, and Go-To-Market one-pagers that map directly into the deck.
- Keep diffs small and scannable so investors and collaborators can follow changes quickly.

Quick index for deck-aligned docs:
- PRD: `docs/Synapse-PRD-v0.1.md` (product story and scope)
- ICP: `docs/Ideal-Customer-Profile.md` (who buys first and why)
- Pricing: `docs/Business-Model/Pricing-Strategy.md`
- Positioning: `docs/Business-Model/Competitive-Positioning.md`
- Architecture & Ops: `docs/architecture/overview.md`, `docs/ops/constraints.md`
- Pilot: `docs/Pilot/DxO-Pilot-Plan.md`
- GTM: `docs/Strategy/Go-To-Market.md`
- Execution + Funding: `docs/Strategy/Execution-Plan-and-Funding.md`
 - Deck Outline: `docs/deck/Deck-Outline.md`


This repo is currently docs-first. Use these guidelines to keep Synapse documentation coherent, searchable, and easy to review. If application code is added later, follow the future-proofing notes below.

## Project Structure
- `docs/`: Product, design, and process docs (e.g., `Synapse-PRD-v0.1.md`).
- `docs/images/`: Diagrams, flows, and screenshots.
- `README.md`: Short project overview.
- Future code: place in `src/`; tests in `tests/` mirroring module paths.

## Build, Test, and Development
- No build step required for docs; edit Markdown locally and use your editor's preview.
- Lint (optional): `markdownlint docs/**/*.md README.md` (install with `npm i -g markdownlint-cli`).
- Link check (optional): `npx markdown-link-check README.md` or target doc.

### Database Migrations (Supabase)
**ALWAYS use migrations for database changes**:

```bash
# 1. Make changes in development branch
supabase db diff --file=feature_name --branch development

# 2. Test migration locally
supabase db reset
supabase db push --branch development

# 3. Review generated migration file
# supabase/migrations/timestamp_feature_name.sql

# 4. Commit migration with descriptive message
git add supabase/migrations/
git commit -m "feat: add user highlights table migration"

# 5. Deploy to development
git push origin develop  # CI/CD handles deployment

# 6. Promote to production (after testing)
git checkout main
git merge develop
git push origin main     # CI/CD promotes migration
```

**Migration Best Practices**:
- ✅ **Always review generated SQL** before committing
- ✅ **Test migrations with sample data** 
- ✅ **Keep migrations atomic** (one logical change per file)
- ✅ **Use descriptive names** (`add_user_highlights_table.sql`)
- ✅ **Include rollback plan** in PR description
- ❌ **Never edit existing migrations** (create new ones instead)
- ❌ **Never bypass migrations** with direct SQL in dashboard
- ❌ **Never delete migration files** (mark as deprecated if needed)

**Migration Commands**:
```bash
# Create migration from schema changes
supabase db diff --file=migration_name --branch development

# Apply migrations to current branch
supabase db push --branch development

# Reset local database (development only!)
supabase db reset

# Check migration status
supabase db status

# Generate TypeScript types from schema
supabase gen types typescript --linked > src/types/database.ts
```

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
