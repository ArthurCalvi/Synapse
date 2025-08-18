# CLAUDE.md

This file provides guidance to Claude Code (claude.ai/code) when working with code in this repository.

## Project Overview

Synapse democratizes GitHub for non-technical team members through an AI-mediated interface built around an innovative "AI Contract System". The project creates a living documentation system (`status.md` + `PRD.md`) for each repository, using AI to process updates while maintaining human oversight through alignment interfaces.

## Current State

This is a documentation-first repository currently in the planning phase. The comprehensive documentation in `/docs/` defines the complete system architecture, data models, and implementation plan.

## Development Commands

Currently documentation-only repository. When code is added:
- **Documentation Linting**: `markdownlint docs/**/*.md README.md`
- **Link Checking**: `npx markdown-link-check README.md`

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

## Testing Strategy

When implementing:
- Test GitHub App webhooks using ngrok locally
- Verify Supabase RLS policies with test users
- Mock AI responses for pipeline testing
- Use normalized schema v2 for all development
- Test unified authorization service flows
- Use Vercel preview deployments for integration testing