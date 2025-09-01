# Synapse

> AI-powered project intelligence for technical teams. Transform any document into living GitHub documentation.

## 🚀 Quick Start

```bash
# 1. Clean up and setup development environment
./scripts/cleanup-docs.sh   # Optional: organizes documentation
./scripts/setup-dev.sh      # Required: creates development environment

# 2. Test GitHub integration  
open test-interface.html    # Verify everything works

# 3. Start development
npm run dev                 # After Next.js setup
```

## 🎯 What is Synapse?

Synapse eliminates the "human context router" role by automatically updating project documentation from any input:

- **Upload any document** → Meeting recordings, PDFs, markdown, presentations
- **AI processes content** → Extracts decisions, tasks, risks, insights  
- **Human reviews changes** → Dynamic alignment form for approval
- **GitHub updates automatically** → Living `status.md` and `PRD.md`

**Result**: Always up-to-date project documentation without manual overhead.

## 🏗️ Architecture (2025 Optimized)

### Environment Strategy
```
Single Supabase Project + Branches (Cost: ~$25/month vs $50+ for dual projects)
├── Production Branch  → Real users (main Git branch)
├── Development Branch → Testing environment (develop Git branch)  
└── Preview Branches   → Feature branches (auto-created)

Vercel Deployment
├── Production    → Custom domain, production env vars
├── Preview (dev) → preview-url.vercel.app, dev env vars
└── Feature URLs  → feature-branch.vercel.app
```

### Tech Stack
- **Frontend**: Next.js + React + Shadcn UI + Tailwind
- **Backend**: Supabase (PostgreSQL + Auth + Storage + Edge Functions)
- **Deployment**: Vercel (serverless functions)  
- **AI Pipeline**: AssemblyAI → Gemini 2.5 Pro → GPT-5 → Claude Sonnet 4
- **GitHub Integration**: GitHub App with webhook handlers

## 📋 Setup Guide

### Prerequisites
- Node.js 18+
- Git
- GitHub account  
- Supabase account
- Vercel account

### Step 1: Environment Setup

1. **Clone and setup**:
   ```bash
   git clone <your-repo>
   cd synapse
   ./scripts/setup-dev.sh
   ```

2. **Create Supabase project** (single project with branches):
   - Go to [supabase.com](https://supabase.com) → Create project: `synapse` (EU region)
   - Run: `supabase link --project-ref <your-project-ref>`
   - Create branch: `supabase db branch create development --persistent`

3. **Deploy database schema**:
   ```bash
   # Copy SQL from docs/github-integration/README.md to create tables
   supabase db diff --file=initial_schema --branch development
   supabase db push --branch development
   ```

### Step 2: GitHub Apps Setup

Create **two GitHub Apps** (development + production):

**Development App** (`Synapse Dev`):
- **Webhook URL**: `https://your-project.supabase.co/functions/v1/github-webhook`
- **Setup URL**: `https://your-project.supabase.co/functions/v1/github-setup`
- **Permissions**: Contents (R/W), Issues (R/W), Pull requests (R), Metadata (R)
- **Events**: installation, installation_repositories, push, issues, pull_request

**Production App** (`Synapse`): Same config for real users

### Step 3: Deploy Functions

```bash
supabase functions deploy github-webhook
supabase functions deploy github-setup  
supabase functions deploy github-api

# Set secrets
supabase secrets set GH_APP_ID=<your-dev-app-id>
supabase secrets set GH_PRIVATE_KEY="<your-dev-private-key>"
supabase secrets set GH_WEBHOOK_SECRET=<your-dev-webhook-secret>
```

### Step 4: Vercel Integration (Automated)

The setup script now includes full Vercel integration:

```bash
# Vercel setup is included in the main setup script
./scripts/setup-dev.sh  # Choose 'y' for both Supabase and Vercel setup

# Or run Vercel setup separately:
./scripts/vercel-management.sh setup
```

**What's automated:**
- Vercel project creation and linking  
- Environment variable synchronization with Supabase branches
- Full-stack preview environments (PR + feature branches)
- Production and development deployment configuration

### Step 5: Test Integration

```bash
# Test complete GitHub integration
open test-interface.html

# Verify: Install app, list repos, read/write files, view webhook events
```

## 🧪 Development Workflow & CI/CD Pipeline

### 🏗️ Architecture Overview

Our CI/CD pipeline uses **GitHub + Supabase integration** for automated branch management:

```
GitHub Branches ←→ Supabase Branches ←→ Deployment Environments
├── main           ↔ production      ↔ Production (auto-deploy)
├── develop        ↔ development     ↔ Development (auto-deploy)
└── feature/*      ↔ pr-{number}     ↔ Preview (auto-created)
```

### 🚀 Daily Development Workflow

#### 1. Feature Development
```bash
# Create feature branch
git checkout develop
git checkout -b feature/new-ai-pipeline

# Make your changes
# ... code, migrations, functions ...

# Push to GitHub → Triggers CI/CD
git push origin feature/new-ai-pipeline
```

**What happens automatically:**
- ✅ **Tests run** (linting, type checking, build)
- ✅ **Preview branch created** (`pr-{number}` in Supabase)
- ✅ **Database migrations applied** to preview branch
- ✅ **Functions deployed** to preview environment
- ✅ **PR comment added** with preview environment details

#### 2. Integration to Development
```bash
# Create PR to develop branch
# → GitHub Actions runs full test suite
# → Preview environment available for review

# After PR approval and merge:
git checkout develop
git pull origin develop              # → Auto-deploys to development
```

**What happens automatically:**
- ✅ **Development branch updated** in Supabase
- ✅ **Migrations applied** to development database
- ✅ **Functions deployed** to development environment
- ✅ **Health checks** validate deployment

#### 3. Production Deployment
```bash
# Create PR from develop to main
# → Full CI/CD validation

# After PR approval and merge:
git checkout main
git pull origin main                 # → Auto-deploys to production
```

**What happens automatically:**
- ✅ **Production database updated** with migrations
- ✅ **Functions deployed** to production
- ✅ **Health checks** ensure system stability
- ✅ **Slack notifications** (if configured)

### 🗄️ Database Migration Workflow

#### Creating Migrations
```bash
# Method 1: Create empty migration
supabase migration new add_user_profiles

# Method 2: Generate from schema diff
supabase db diff --file=add_user_profiles --branch development
```

#### Testing Migrations
```bash
# Test on development branch
supabase db push --branch development

# Or test on local development
supabase db reset  # Reset local DB
supabase db push   # Apply all migrations
```

#### Migration Best Practices
```bash
# ✅ Good migration example
supabase migration new add_user_profiles

-- In the migration file:
-- Create table with proper indexes
CREATE TABLE user_profiles (
  id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
  user_id UUID REFERENCES auth.users(id) ON DELETE CASCADE,
  created_at TIMESTAMP DEFAULT NOW()
);
CREATE INDEX idx_user_profiles_user_id ON user_profiles(user_id);
```

### 🔄 CI/CD Pipeline Details

#### 📋 Pipeline Stages

1. **Quality Checks** (Every push/PR)
   ```yaml
   ✅ ESLint + Prettier
   ✅ TypeScript type checking
   ✅ Unit tests
   ✅ Build verification
   ✅ Security scanning (PRs)
   ```

2. **Full-Stack Preview Environments** (PRs and feature branches)
   ```yaml
   ✅ Create Supabase preview branch (pr-{number})
   ✅ Apply database migrations to preview branch
   ✅ Deploy Edge Functions to preview environment
   ✅ Deploy Vercel preview with branch-specific env vars
   ✅ Run full-stack health checks (DB + API + Frontend)
   ✅ Generate complete environment URLs (frontend + database)
   ✅ Add detailed PR comments with testing instructions
   ```

3. **Full-Stack Environment Deployment** (main/develop)
   ```yaml
   ✅ Deploy to Supabase target branch (production/development)
   ✅ Run database migrations with rollback safety
   ✅ Deploy Edge Functions to target environment
   ✅ Deploy to Vercel with environment-specific variables
   ✅ Coordinate Supabase + Vercel deployment timing
   ✅ Full-stack health checks (database + frontend + functions)
   ✅ Slack/notification with deployment URLs
   ```

4. **Full-Stack Cleanup** (PR closed)
   ```yaml
   ✅ Delete Supabase preview branch and data
   ✅ Cleanup Vercel preview deployments (automatic)
   ✅ Remove temporary environment variables
   ✅ Add cleanup confirmation comment with summary
   ✅ Zero resource leakage - complete environment removal
   ```

#### 🔧 Required GitHub Secrets

Set these in your repository settings:

```bash
# Supabase Configuration
SUPABASE_PROJECT_REF=your-project-ref
SUPABASE_ACCESS_TOKEN=sbp_your-token
SUPABASE_ANON_KEY=your-anon-key

# Vercel Configuration (for full-stack CI/CD)
VERCEL_TOKEN=your-vercel-token
VERCEL_ORG_ID=your-org-id          # From .vercel/project.json
VERCEL_PROJECT_ID=your-project-id  # From .vercel/project.json

# Optional: Notifications
SLACK_WEBHOOK_URL=https://hooks.slack.com/...
SNYK_TOKEN=your-snyk-token  # For security scanning
```

### 🎯 Branch Strategy

#### Branch Types & Purposes

| Branch Type | Supabase Branch | Auto-Deploy | Purpose |
|-------------|-----------------|-------------|---------|
| `main` | `production` | ✅ | Live production environment |
| `develop` | `development` | ✅ | Stable development environment |
| `feature/*` | `pr-{number}` | ✅ | Isolated feature development |
| `hotfix/*` | `pr-{number}` | ✅ | Emergency production fixes |

#### Environment URLs

```bash
# Production
https://your-project-ref.supabase.co

# Development  
https://development-your-project-ref.supabase.co

# Preview (example)
https://pr-123-your-project-ref.supabase.co
```

### ⚡ Quick Commands Reference

```bash
# Development
npm run dev                          # Start local development
npm run build                        # Build for production
npm run lint                         # Run linting
npm run test                         # Run tests

# Supabase
supabase branches list               # List all branches
supabase migration new <name>        # Create new migration
supabase db push --branch <branch>   # Apply migrations
supabase functions deploy            # Deploy functions
supabase status                      # Check local status

# Git + CI/CD
git checkout -b feature/my-feature   # → Creates preview environment
git push origin feature/my-feature   # → Triggers full CI/CD
```

## 📖 Documentation Guide

### Quick Navigation
- **Setup Issues**: Check `docs/development/vercel-setup.md` for Vercel problems
- **GitHub Integration**: See `docs/github-integration/README.md` for webhook issues
- **Database**: Migration best practices in `AGENTS.md`
- **Architecture**: System overview in `docs/architecture/overview.md`

### Documentation Structure
```
docs/
├── README.md                    # Documentation index
├── Synapse-PRD.md              # Product requirements
├── Implementation-Plan.md       # Development roadmap
├── github-integration/          # Complete GitHub setup code
│   ├── README.md               # Setup instructions  
│   ├── webhook-handler.ts      # Event processing
│   ├── setup-handler.ts        # Post-install flow
│   └── api-handler.ts          # Repository operations
├── development/
│   ├── environments.md         # Supabase branching workflow
│   ├── vercel-setup.md         # Complete Vercel guide
│   └── deployment.md           # CI/CD pipeline
├── ai-pipeline/
│   └── overview.md             # Document processing chain
└── database/
    └── schema.md               # PostgreSQL structure
```

## 🛠️ Setup & Configuration

### 🔧 Initial Setup Steps

1. **Run the setup script:**
   ```bash
   ./scripts/setup-dev.sh
   ```

2. **Configure GitHub Secrets:**
   Go to GitHub repository → Settings → Secrets and variables → Actions
   ```bash
   SUPABASE_PROJECT_REF=your-project-ref-here
   SUPABASE_ACCESS_TOKEN=sbp_your-access-token
   SUPABASE_ANON_KEY=your-anon-key
   SLACK_WEBHOOK_URL=https://hooks.slack.com/... (optional)
   ```

3. **Enable Supabase GitHub Integration:**
   - Visit: `https://supabase.com/dashboard/project/YOUR-PROJECT-REF`
   - Go to Settings → Integrations
   - Click "Enable GitHub Integration"
   - Authorize Supabase to access your repository
   - Configure branch mappings:
     - `main` → production branch
     - `develop` → development branch  
     - `feature/*` → preview branches

### 📋 Environment Configuration

#### Supabase Branch Mapping
```yaml
# Automatic mappings after GitHub integration:
GitHub Branch → Supabase Branch → Environment
main          → production      → Production
develop       → development     → Development  
feature/*     → pr-{number}     → Preview
hotfix/*      → pr-{number}     → Preview
```

#### Environment Variables Setup
```bash
# .env.local (for local development)
NEXT_PUBLIC_SUPABASE_URL=https://your-project-ref.supabase.co
NEXT_PUBLIC_SUPABASE_ANON_KEY=your-anon-key
SUPABASE_SERVICE_ROLE_KEY=your-service-role-key

# For different branches (automatic in CI/CD):
# Development: https://development-your-project-ref.supabase.co
# Preview: https://pr-123-your-project-ref.supabase.co
```

## 🔧 Common Commands

```bash
# Development
npm run dev                          # Start development server
npm run build                        # Build for production
npm run lint                         # Run linting
npm run test                         # Run tests

# Supabase Management
supabase branches list               # View all branches
supabase branches create <name>      # Create new branch
supabase branches delete <name>      # Delete branch
supabase migration new <name>        # Create migration
supabase db push --branch <branch>   # Apply migrations
supabase functions deploy            # Deploy all functions
supabase status                      # Check local status

# CI/CD & Git
git checkout -b feature/my-feature   # Create feature → auto-creates preview
git push origin feature/my-feature   # Deploy → triggers full CI/CD
git checkout develop && git pull     # Update dev → auto-deploys
git checkout main && git pull        # Update prod → auto-deploys

# Troubleshooting
supabase link --project-ref <ref>    # Re-link if connection lost
supabase db reset                    # Reset local database
npm run lint:fix                     # Fix linting issues
```

## 🚨 Troubleshooting Guide

### Common Issues & Solutions

#### 1. **GitHub Actions Failing**
```bash
# Check ALL GitHub Secrets are set:
- SUPABASE_PROJECT_REF
- SUPABASE_ACCESS_TOKEN  
- SUPABASE_ANON_KEY
- VERCEL_TOKEN          # For full-stack deployments
- VERCEL_ORG_ID         # From .vercel/project.json
- VERCEL_PROJECT_ID     # From .vercel/project.json

# Verify CLI versions in workflow
env:
  SUPABASE_CLI_VERSION: 'latest'
  VERCEL_CLI_VERSION: 'latest'
```

#### 2. **Supabase Branch Not Creating**
```bash
# Verify GitHub integration is enabled
# Check branch name follows pattern:
- feature/* → Creates preview branch
- main → Uses production branch  
- develop → Uses development branch

# Manual branch creation:
supabase branches create pr-123 --project-ref YOUR-REF
```

#### 3. **Migration Failures**
```bash
# Check migration syntax:
supabase migration list
supabase db diff --file=test_migration --branch development

# Fix migration issues:
supabase db reset  # Reset local
supabase db push   # Reapply all
```

#### 4. **Preview Environment Not Working**
```bash
# Check PR workflow logs:
GitHub → Actions tab → Check "Branch Environment Management"

# Manual preview creation:
supabase branches create pr-NUMBER --project-ref YOUR-REF
supabase db push --project-ref YOUR-REF --branch pr-NUMBER
```

#### 5. **Local Development Issues**
```bash
# Reset everything:
supabase stop
supabase db reset
supabase start
npm install
npm run dev

# Check environment variables:
cat .env.local
```

#### 6. **Vercel Deployment Issues**
```bash
# Check Vercel project linking:
cat .vercel/project.json  # Should contain orgId and projectId

# Test Vercel authentication:
./scripts/vercel-management.sh list

# Manual deployment test:
vercel --token $VERCEL_TOKEN

# Environment variable issues:
./scripts/vercel-management.sh sync-env preview

# Check deployment logs:
vercel logs --token $VERCEL_TOKEN
```

#### 7. **Full-Stack Preview Environment Issues**
```bash
# Check if both environments were created:
# 1. Supabase branch: supabase branches list
# 2. Vercel deployment: Check GitHub Actions logs

# Manual full-stack setup:
supabase branches create pr-123 --project-ref YOUR-REF
./scripts/vercel-management.sh deploy preview

# Health check both services:
curl https://pr-123-YOUR-REF.supabase.co/rest/v1/
curl https://your-preview-url.vercel.app/api/health
```

### 📞 Getting Help

#### Check Full-Stack Pipeline Status
1. **GitHub Actions**: Repository → Actions tab
2. **Supabase Logs**: Dashboard → Logs section  
3. **Vercel Deployments**: Dashboard → Deployments tab
4. **Branch Status**: `supabase branches list`
5. **Vercel Status**: `./scripts/vercel-management.sh list`

#### Debug Commands
```bash
# Supabase debugging
supabase --debug db push --branch development
supabase --debug branches create test-branch

# Vercel debugging  
vercel --debug --token $VERCEL_TOKEN
./scripts/vercel-management.sh list

# Full-stack connectivity tests
supabase status
curl -H "apikey: YOUR-ANON-KEY" https://YOUR-REF.supabase.co/rest/v1/
curl https://your-deployment.vercel.app/api/health

# Database & migration validation
supabase migration list
supabase db diff --file=check_schema
```

#### Support Resources
- **Supabase Docs**: https://supabase.com/docs
- **Vercel Docs**: https://vercel.com/docs
- **GitHub Actions**: https://docs.github.com/en/actions  
- **Project Issues**: Create an issue in this repository

## 🚦 Current Status

- ✅ **Full-Stack CI/CD Pipeline** (Supabase + Vercel integrated deployment)
- ✅ **Automated Environment Management** (preview, development, production)
- ✅ **GitHub Integration** (webhook handlers + test interface)
- ✅ **Cost-Optimized Architecture** (50% savings with Supabase branches vs dual projects)
- ✅ **Professional DevOps** (automated setup scripts + health checks)
- ✅ **2025 Best Practices** (Supabase Branching 2.0 + serverless deployment)

**Ready for full-stack development!** 🚀

## 🆘 Getting Help

### Common Issues
1. **GitHub webhook not working**: Check `docs/github-integration/README.md`
2. **Vercel deployment failed**: See `docs/development/vercel-setup.md`  
3. **Database migration issues**: Follow practices in `AGENTS.md`
4. **Environment variables missing**: Verify setup in `docs/development/environments.md`

### Troubleshooting Steps
1. **Check service connections**: `supabase status`, `./scripts/vercel-management.sh list`
2. **Verify environment setup**: `./scripts/vercel-management.sh sync-env preview`
3. **Test GitHub integration**: `open test-interface.html`
4. **Check logs**: GitHub Actions, Vercel dashboard, Supabase logs
5. **Test full-stack preview**: Create test PR and verify both database + frontend deploy

## 🎯 Success Criteria

**Phase 1 Complete When**:
- ✅ **GitHub App** installs successfully and receives webhook events
- ✅ **Database Integration** migrations work across all branches (main/develop/preview)
- ✅ **Frontend Deployment** Vercel deploys to production, development, and preview environments
- ✅ **Full-Stack Preview Environments** PRs create complete isolated environments with both database branches and frontend deployments
- ✅ **CI/CD Pipeline** automatically coordinates Supabase + Vercel deployments
- ✅ **Environment Cleanup** preview environments are automatically cleaned up on PR close

**Ready for Phase 2**: Next.js application development with complete DevOps pipeline

---

**Questions?** Check the documentation in `/docs/` or create an issue.