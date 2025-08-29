# Synapse Implementation Plan

## Development Workflow

### Environment Strategy

**Two-Environment Setup**:
- **Development** (`develop` branch): Supabase Dev + Vercel Preview + GitHub App Dev
- **Production** (`main` branch): Supabase Prod + Vercel Prod + GitHub App Prod

**Benefits**:
- Safe environment to break things
- Proper CI/CD pipeline
- Production stability
- Easy rollbacks

See `/docs/development/environments.md` for complete setup guide.

### Repository Structure
```
synapse/
├── .github/workflows/    # CI/CD pipelines
├── docs/                 # Documentation
├── supabase/            # Database + Edge Functions
│   ├── functions/       # Serverless functions
│   ├── migrations/      # Database migrations
│   └── config.toml      # Supabase config
├── src/                 # Next.js application
├── test-interface.html  # GitHub integration test
└── package.json
```

## Phase 1: Environment & GitHub Integration (Week 1)

### Step 1: Create Development Infrastructure

```bash
# 1. Create single Supabase project with branches (Recommended 2025)
# - Project: synapse (EU region)
# - Branches: development (persistent), production (main)

# 2. Setup repository branches  
git checkout -b develop
git push -u origin develop

# 3. Configure Vercel (see docs/development/vercel-setup.md)
# - Import GitHub repository
# - Set main branch as production
# - Enable preview deployments for develop branch
# - Configure environment variables per environment
```

### Step 2: Database Setup

Create schema using Supabase Branching 2.0:
```bash
# 1. Link to your Supabase project
supabase link --project-ref <your-project-ref>

# 2. Create persistent development branch
supabase db branch create development --persistent

# 3. Apply initial schema (copy SQL from github-integration/README.md)
supabase db diff --file=initial_schema --branch development
supabase db push --branch development

# Core tables created:
# - github_installations, github_repositories
# - projects, github_events
```

### Step 3: Create GitHub Apps

**Development App** (`Synapse Dev`):
- Webhook: `https://your-project.supabase.co/functions/v1/github-webhook`
- Setup: `https://your-project.supabase.co/functions/v1/github-setup`  
- Install on test repositories only

**Production App** (`Synapse`):
- Webhook: `https://your-project.supabase.co/functions/v1/github-webhook`
- Setup: `https://your-project.supabase.co/functions/v1/github-setup`
- Install on real user repositories

### Step 4: Deploy Edge Functions

```bash
# Deploy functions (works for all branches)
supabase functions deploy github-webhook
supabase functions deploy github-setup
supabase functions deploy github-api

# Set secrets (same for all branches in single project)
supabase secrets set GH_APP_ID=<dev-app-id-for-testing>
supabase secrets set GH_PRIVATE_KEY="<dev-private-key>"
supabase secrets set GH_WEBHOOK_SECRET=<dev-webhook-secret>
```

### Step 5: Test GitHub Integration

Use `test-interface.html` to verify:
- [x] Install GitHub App (dev version)
- [x] Webhook events received and logged
- [x] List accessible repositories  
- [x] Read file content
- [x] Write/update files
- [x] All operations working in dev environment

**Success Criteria**: Complete CRUD operations on GitHub via dev environment

## Phase 2: Next.js Application (Week 2)

### Step 1: Initialize Next.js Project

```bash
# Create Next.js app on develop branch
npx create-next-app@latest synapse --typescript --tailwind --app
cd synapse

# Install dependencies
npm install @supabase/supabase-js @supabase/auth-helpers-nextjs
npm install @radix-ui/react-* # Shadcn components
npm install @octokit/rest @octokit/webhooks
```

### Step 2: Configure Environment Variables

Create `.env.local` for development:
```env
NEXT_PUBLIC_SUPABASE_URL=https://synapse-dev.supabase.co
NEXT_PUBLIC_SUPABASE_ANON_KEY=dev_anon_key
SUPABASE_SERVICE_KEY=dev_service_key

GITHUB_APP_ID=dev_app_id
GITHUB_APP_PRIVATE_KEY="-----BEGIN PRIVATE KEY-----..."
GITHUB_WEBHOOK_SECRET=dev_webhook_secret
```

### Step 3: Build Core UI Components

1. **Authentication Flow**
   - Supabase Auth with GitHub provider
   - User session management
   - Protected routes

2. **Project Dashboard** 
   - List user's repositories
   - Project cards with status
   - Install GitHub App flow

3. **Status Viewer**
   - Render status.md beautifully
   - Highlight system (visual changes)
   - Acknowledgment tracking

### Step 4: API Routes (GitHub Integration)

```typescript
// pages/api/github/repos.ts - List repositories
// pages/api/github/files.ts - File operations
// pages/api/projects/[id].ts - Project management
```

**Success Criteria**: Functional Next.js app with GitHub integration

## Phase 3: AI Pipeline (Week 3)

### Step 1: Document Upload System

1. **Supabase Storage Configuration**
   - Create buckets for documents and outputs
   - Setup signed URL generation
   - File type validation

2. **Upload Interface**
   - Drag-and-drop component
   - Multiple file types (audio, PDF, markdown)
   - Progress indicators

### Step 2: AI Processing Chain

```bash
# Add AI service environment variables
ASSEMBLYAI_API_KEY=...
GEMINI_API_KEY=...
OPENAI_API_KEY=...
ANTHROPIC_API_KEY=...
```

1. **Supabase Edge Function**: `ai-processor`
   - Handle document processing pipeline
   - AssemblyAI → Gemini → GPT-5 → Claude
   - Error handling and retries

2. **Database Integration**
   - `ai_alignment_sessions` table
   - Store processing status and outputs
   - Link to document updates

### Step 3: Alignment Interface

1. **Dynamic Form Generation**
   - Parse GPT-5 questions
   - Render form components
   - Collect user responses

2. **Diff Preview**
   - Show proposed changes
   - Side-by-side comparison
   - Approval workflow

### Step 4: GitHub Updates

1. **Apply Changes**
   - Update status.md and PRD.md
   - Create highlights for team members
   - Commit to repository

**Success Criteria**: End-to-end document processing pipeline

## Phase 4: Production Deployment (Week 4)

### Step 1: CI/CD Pipeline

Setup GitHub Actions (`.github/workflows/ci.yml`):
- Run tests on PR
- Deploy functions to dev on develop push
- Deploy functions to prod on main push
- Run database migrations
- Health checks

### Step 2: Production Environment

```bash
# Deploy to production
git checkout main
git merge develop
git push origin main

# Triggers:
# - Vercel production deployment
# - Supabase function deployment (prod)  
# - Database migrations (prod)
# - Health checks
```

### Step 3: Monitoring & Observability

1. **Health Checks**
   - API endpoint monitoring
   - Database connectivity
   - External service status

2. **Error Tracking**
   - Sentry integration
   - Error alerts
   - Performance monitoring

3. **User Analytics**
   - Usage metrics
   - Feature adoption
   - Performance insights

**Success Criteria**: Production-ready application with monitoring

## Development Best Practices

### Git Workflow
```bash
# Feature development
git checkout develop
git pull origin develop
git checkout -b feature/new-feature

# Push to develop for testing
git push origin develop  # → Vercel preview deployment

# Production deployment
git checkout main
git merge develop
git push origin main     # → Production deployment
```

### Testing Strategy
- **Unit Tests**: Jest + React Testing Library
- **Integration Tests**: Against development database
- **E2E Tests**: Playwright against preview deployments
- **Load Tests**: Against development environment

### Code Quality
- **TypeScript**: Strict mode enabled
- **ESLint**: Standard configuration
- **Prettier**: Code formatting
- **Husky**: Pre-commit hooks

## Quick Reference

### Environment URLs
- **Dev Frontend**: `https://synapse-git-develop-yourname.vercel.app`
- **Prod Frontend**: `https://synapse.yourdomain.com`
- **Dev Supabase**: `https://synapse-dev.supabase.co`
- **Prod Supabase**: `https://synapse-prod.supabase.co`

### Key Commands
```bash
# Switch Supabase environment
supabase link --project-ref <project-ref>

# Deploy functions
supabase functions deploy

# Run migrations  
supabase db push

# Local development
npm run dev

# Test GitHub integration
open test-interface.html
```

### Current Status

**Phase 1: GitHub Integration** ✅ Ready to implement
- Complete implementation code provided
- Test interface ready
- Documentation comprehensive

**Next Steps**: Create development environment and test GitHub integration