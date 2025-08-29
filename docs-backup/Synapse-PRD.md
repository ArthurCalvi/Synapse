# Synapse - Product Requirements Document

## Executive Summary

Synapse transforms any document (meeting recordings, PDFs, markdown) into updated GitHub documentation through an AI-mediated process. It maintains living project documentation (`status.md` + `PRD.md`) that keeps technical teams aligned without constant meetings.

## Problem Statement

Technical leaders spend 10+ hours/week as "human context routers" - manually updating documentation after meetings, answering "what did we decide?" questions, and keeping teams aligned across multiple information sources.

## Solution

An AI pipeline that:
1. Accepts any document type (audio, PDF, markdown, text)
2. Extracts decisions, tasks, and insights via AI analysis
3. Generates alignment questions for human review
4. Updates GitHub documentation automatically

## Target Users

- **Primary**: Technical leaders at small teams (2-20 people)
- **Secondary**: Senior engineers wearing PM hats
- **Ideal Customer**: Startup CTOs, agency tech leads, freelance developers

## Core Features (MVP)

### 1. Document Processing
- Upload: Audio files, PDFs, markdown, text
- AI Pipeline: AssemblyAI → Gemini 2.5 Pro → GPT-5 → Claude Sonnet 4
- Output: Structured updates to `status.md` and `PRD.md`

### 2. GitHub Integration
- GitHub App for repository access
- Direct file updates (no PR required for MVP)
- Webhook handling for sync

### 3. Alignment Interface
- Dynamic forms from AI-generated questions
- Preview changes before applying
- Human approval required for all updates

### 4. Visual Collaboration
- Highlight system showing recent changes
- Color-coded by contributor
- Acknowledgment tracking

## Technical Architecture

### Stack
- **Frontend**: Next.js + React + Shadcn UI
- **Backend**: Supabase (PostgreSQL + Auth + Storage + Edge Functions)
- **Deployment**: Vercel (serverless functions)
- **Cache**: Upstash Redis (90s TTL for GitHub tokens)

### Key Components
1. **GitHub App**: Repository access and webhooks
2. **AI Pipeline**: Document processing chain
3. **Database**: Normalized PostgreSQL schema
4. **Storage**: Supabase for documents and AI outputs

## Implementation Phases

### Phase 1: GitHub Foundation (Current)
- GitHub App with webhook handling
- Installation and repository sync
- Basic file read/write operations
- HTML test interface

### Phase 2: Core Pipeline
- Document upload interface
- AI processing integration
- Alignment form generation
- Status/PRD updates

### Phase 3: Polish
- Highlight system
- Update locking
- Error handling
- Production UI

## Pricing Model

- **Base**: $299/month (5 users, unlimited processing)
- **Additional seats**: $20/month per user
- **Value prop**: Replaces multiple AI tools, saves 10+ hours/week

## Success Metrics

- Time from document → updated documentation
- Active contributors per project
- Alignment form completion rate

## Security

- GitHub App with least-privilege permissions
- No storage of user tokens (only installation tokens)
- RLS policies for data isolation
- Audit trail for all changes