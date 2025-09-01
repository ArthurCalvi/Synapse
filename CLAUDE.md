# CLAUDE.md

This file provides guidance to Claude Code (claude.ai/code) when working with code in this repository.

## Project Overview

Synapse democratizes GitHub for non-technical team members through an AI-mediated interface built around an innovative "AI Contract System". The project creates a living documentation system (`status.md` + `PRD.md`) for each repository, using AI to process updates while maintaining human oversight through alignment interfaces.

## Current State

This is a documentation-first repository currently in the planning phase. The comprehensive documentation in `/docs/` defines the complete system architecture, data models, and implementation plan.

## Development Commands

### Current Commands
- **Documentation Linting**: `markdownlint docs/**/*.md README.md`
- **Link Checking**: `npx markdown-link-check README.md`
- **Setup Development**: `./scripts/setup-dev.sh`

### Main Development Commands (After Setup)
- **Local Development**: `npm run dev`
- **Build & Test**: `npm run build && npm run test && npm run lint`
- **Supabase Status**: `supabase status && supabase branches list`

## Technology Stack (Planned)

- **Frontend**: Next.js + React + Shadcn UI + Tailwind CSS
- **Backend**: Vercel Serverless Functions + Supabase (PostgreSQL + Auth + Storage)
- **AI Pipeline**: AssemblyAI → Gemini 2.5 Pro → GPT-5 with reasoning → Claude Sonnet 4 text_editor
- **Caching**: Upstash Redis (EU region, 90s TTL for GitHub tokens)
- **Authorization**: Unified service bridging Supabase Auth + GitHub App permissions
- **GitHub Integration**: GitHub App with REST/GraphQL API

## Architecture

Three-tier architecture with clear separation:
1. **Client Layer**: Next.js React application
2. **Server Layer**: Vercel serverless functions for API and GitHub integration
3. **Services Layer**: Supabase for database, auth, storage, and background jobs

Key integration flow:
1. User uploads document to Supabase Storage (direct browser upload)
2. AI pipeline processes: transcription → extraction → synthesis → integration
3. Alignment form generated for human review
4. Approved changes create GitHub pull request with updated `contract.md`

## Critical Files and Patterns

- **`status.md`**: Living project status with vision, current state, tasks, and decisions
- **`PRD.md`**: Detailed product requirements and technical specifications
- **`/auxiliary/`**: Supporting documentation and technical details
- **`/docs/Synapse-PRD-v0.1.md`**: Complete product requirements and technical specification
- **`/AGENTS.md`**: Repository guidelines and coding standards
- **`/docs/data-model/`**: Database schemas and relationships
- **`/docs/ai/Pipeline-Specifications.md`**: AI processing chain details

## Development Guidelines

From AGENTS.md:
- **Commit Format**: Use Conventional Commits (`docs:`, `feat:`, `fix:`, `refactor:`, etc.)
- **Markdown**: ATX headers, ~100 char line wrapping, capitalize filenames with hyphens
- **Code Structure** (when added): Source in `src/`, tests in `tests/`
- **Security**: Never commit secrets, use environment variables for all credentials

## Database Schema

Normalized schema (v2) in Supabase:
- `projects`: Core project entities linked to GitHub repositories
- `github_repositories`: Normalized GitHub repo data
- `ai_alignment_sessions`: Document processing and AI alignment
- `project_members`: Role-based access control
- `highlights`: Collaborative change tracking
- Comprehensive RLS policies for security
- Proper indexes and constraints for performance

## GitHub App Permissions

Least-privilege model:
- **Read**: Contents, metadata, pull requests
- **Write**: Contents (for contract.md), pull requests
- **Webhooks**: Installation events, pull request events
- Installation tokens cached for 90 seconds in Redis

## AI Pipeline Structure

Four-stage pipeline with retry logic:
1. **Transcription**: AssemblyAI (audio/video only)
2. **Analysis**: Gemini 2.5 Pro (document understanding and context)
3. **Reasoning**: GPT-5 with reasoning (alignment questions and change intents)
4. **Writing**: Claude Sonnet 4 text_editor (status and PRD updates)

- **Retry Strategy**: Exponential backoff, 3 attempts, handles rate limits
- **Error Handling**: Comprehensive logging and user feedback
- **Storage**: All artifacts stored in Supabase Storage with references

## Implementation Phases

**Phase 1**: GitHub App + Next.js scaffold + Supabase schema
**Phase 2**: Document upload + AI pipeline + alignment forms
**Phase 3**: Highlighting system + locking + UI polish

## Recent Fixes (Pre-Development)

1. **Contract Philosophy**: Updated to use `status.md` + `PRD.md` terminology
2. **AI Models**: Changed from "o3" references to GPT-5 with reasoning
3. **Database Schema**: Redesigned with proper normalization (schema-v2.md)
4. **Security**: Comprehensive RLS policies and unified authorization service
5. **GitHub Permissions**: Documented rationale for Contents R/W access
6. **Tool Versions**: Updated Claude text_editor tool versions

## Development Workflow

### Feature Development Process

**ALWAYS follow this 5-step process when developing new features:**

#### Step 1: Start New Feature
```bash
# Start from latest develop branch
git checkout develop && git pull origin develop

# Create descriptive feature branch
git checkout -b feature/descriptive-name
git push origin feature/descriptive-name
```

**What happens automatically:**
- GitHub Actions creates isolated preview Supabase branch (`pr-{number}`)
- Complete database copy for safe experimentation
- Edge Functions deployed to preview environment

#### Step 2: Develop & Test in Isolation
```bash
# Make code changes
# Create database migrations if needed:
supabase migration new descriptive_migration_name

# Push changes - applies to preview branch only
git add . && git commit -m "feat: descriptive commit message"
git push origin feature/descriptive-name
```

**Testing in preview environment:**
- Database: `pr-{number}` branch (completely isolated)
- URL: `https://pr-{number}-PROJECT-REF.supabase.co`
- Break things freely - no impact on other environments

#### Step 3: Create Pull Request
- Create PR from feature branch to `develop`
- Team reviews changes in isolated preview environment
- CI/CD runs full test suite automatically

#### Step 4: Integration Testing (Development Environment)
- After PR approval, merge to `develop`
- Changes auto-deploy to development environment
- Test integration with other team features

#### Step 5: Production Deployment
- Create PR from `develop` to `main`
- After approval, merge triggers production deployment
- Real users get your feature

### CLI Usage Guidelines

**Supabase CLI Commands:**
```bash
# Branch management
supabase branches list                    # View all environments
supabase branches create branch-name      # Create new branch
supabase branches delete branch-name      # Clean up old branches

# Database operations  
supabase migration new migration-name     # Create migration
supabase db push --branch branch-name     # Apply migrations
supabase db diff --file=migration-name    # Generate migration from changes
supabase db reset                         # Reset local database

# Function management
supabase functions deploy                 # Deploy all functions
supabase functions deploy function-name   # Deploy specific function
supabase functions serve                  # Test functions locally

# Project management
supabase link --project-ref PROJECT-REF  # Link to Supabase project
supabase status                          # Check local status
```

**GitHub CLI Commands:**
```bash
# Repository operations
gh repo view                             # View repository info
gh pr create --title "Title" --body "Description"  # Create pull request
gh pr list                               # List open pull requests  
gh pr merge PR-NUMBER                    # Merge pull request

# Branch operations
gh pr checkout PR-NUMBER                 # Checkout PR locally
gh pr view PR-NUMBER                     # View PR details
gh pr review PR-NUMBER --approve         # Approve PR

# Issue tracking
gh issue create --title "Title" --body "Description"
gh issue list                            # List open issues
gh issue view ISSUE-NUMBER               # View issue details
```

### CLI Documentation Resource

**If unsure about CLI commands, use MCP Context7:**
- For Supabase CLI: Ask about `/supabase/cli` documentation
- For GitHub CLI: Ask about `/cli/cli` documentation  
- Get up-to-date command syntax and examples
- Learn advanced usage patterns and best practices

Example: "How do I create a Supabase branch with seed data using MCP Context7?"

### Development Rules & Best Practices

**Branch Naming:**
- `feature/user-authentication` ✅
- `fix/login-bug-critical` ✅  
- `docs/update-api-guide` ✅
- `awesome-stuff` ❌

**Migration Best Practices:**
- Always test migrations in preview branch first
- Use descriptive migration names
- Include rollback considerations
- Add indexes for performance
- Use proper PostgreSQL data types

**Commit Message Format:**
- `feat: add user authentication system`
- `fix: resolve login timeout issue`
- `docs: update API documentation`
- `refactor: optimize database queries`

**Never Do:**
- Push directly to `main` or `develop` branches
- Skip the preview environment testing
- Commit secrets or environment variables
- Delete production or development branches
- Deploy without running tests first

## Testing Strategy

When implementing:
- Test GitHub App webhooks using ngrok locally
- Verify Supabase RLS policies with test users
- Mock AI responses for pipeline testing
- Use normalized schema v2 for all development
- Test unified authorization service flows
- Use Vercel preview deployments for integration testing
- **Always test database migrations in preview branch first**
- **Use preview environments for stakeholder demos**