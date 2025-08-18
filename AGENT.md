# AGENT.md

## Commands
- **Docs Lint**: `markdownlint docs/**/*.md README.md` (install: `npm i -g markdownlint-cli`)
- **Link Check**: `npx markdown-link-check README.md` or target doc
- **Future Code**: Source in `src/`, tests in `tests/` (not yet implemented)

## Architecture & Stack (Planned)
- **Frontend**: Next.js + React + Shadcn UI + Tailwind CSS
- **Backend**: Vercel Serverless Functions + Supabase (PostgreSQL + Auth + Storage)
- **AI Pipeline**: AssemblyAI → Gemini 2.5 Pro → GPT-5 with reasoning → Claude Sonnet 4 text_editor
- **Caching**: Upstash Redis (EU, 90s TTL for GitHub tokens)
- **Database**: Normalized schema v2 in `/docs/data-model/schema-v2.md`

## Key Files & Structure
- **Core Contract**: `status.md` + `PRD.md` (living documentation system)
- **Specs**: `/docs/Synapse-PRD-v0.1.md` (complete requirements)
- **Schema**: `/docs/data-model/` (database design)
- **AI Pipeline**: `/docs/ai/Pipeline-Specifications.md`

## Code Style (From AGENTS.md + CLAUDE.md)
- **Commits**: Conventional Commits (`docs:`, `feat:`, `fix:`, `refactor:`)
- **Markdown**: ATX headers (`#`), ~100 char wrapping, one sentence per line
- **Files**: Title Case with hyphens (`Synapse-PRD-v0.1.md`)
- **Security**: Never commit secrets, use environment variables
- **Tests**: Mock AI responses, test GitHub webhooks with ngrok, verify Supabase RLS
