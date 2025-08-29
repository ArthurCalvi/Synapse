# Development Environments

## Overview

Synapse uses a **single Supabase project with branches** for better cost and migration management:

```
[main branch] → Production (Vercel + Supabase production branch)
[develop branch] → Development (Vercel Preview + Supabase development branch)
```

## Environment Strategy

### Development Environment (`develop` branch)
- **Supabase**: `development` branch in single project
- **Vercel**: Preview deployments on every push
- **GitHub App**: Separate dev app for testing
- **Purpose**: Break things, test features, experiment

### Production Environment (`main` branch)  
- **Supabase**: `production` branch in single project
- **Vercel**: Production deployment
- **GitHub App**: Production app for real users
- **Purpose**: Stable, tested features only

## Supabase Setup (Branching 2.0 - Latest Workflow)

### 1. Create Single Project

```bash
# Single project with branches
Project Name: synapse
Region: EU (Frankfurt)
Database Password: [secure-password]

# Create branches (Branching 2.0)
supabase db branch create development --persistent
supabase db branch create staging --persistent  # optional
```

### Supabase Branching 2.0 Benefits (2025)
- ✅ **Isolated environments**: Each branch is a complete Supabase instance
- ✅ **Git integration**: Automatic branch creation from Git pushes
- ✅ **Dashboard management**: Make changes directly in dashboard, pull to code
- ✅ **Direct copy of production**: Schema, functions, and configurations included
- ✅ **Automatic seeding**: Runs ./supabase/seed.sql on branch creation
- ✅ **Safe API keys**: Each branch has distinct API keys and passwords

### Branch Types Available
- **Preview Branches**: Temporary branches tied to pull requests (auto-deleted)
- **Persistent Branches**: Long-lived branches for staging/development (manually managed)
- **Main Branch**: Production environment

### 2. Environment Variables

**Development** (`.env.local`):
```env
# Supabase (single project)
NEXT_PUBLIC_SUPABASE_URL=https://your-project.supabase.co
NEXT_PUBLIC_SUPABASE_ANON_KEY=your-anon-key
SUPABASE_SERVICE_KEY=your-service-key
SUPABASE_DB_BRANCH=development

# GitHub App (Dev)
GITHUB_APP_ID=dev-app-id
GITHUB_APP_PRIVATE_KEY="-----BEGIN PRIVATE KEY-----\n..."
GITHUB_WEBHOOK_SECRET=dev-webhook-secret
GITHUB_CLIENT_ID=dev-client-id
GITHUB_CLIENT_SECRET=dev-client-secret

# AI Services (shared across environments)
ASSEMBLYAI_API_KEY=...
GEMINI_API_KEY=...
OPENAI_API_KEY=...
ANTHROPIC_API_KEY=...

# Redis (optional)
UPSTASH_REDIS_URL=...
UPSTASH_REDIS_TOKEN=...
```

**Production** (Vercel env vars):
```env
# Supabase (same project, different branch)
NEXT_PUBLIC_SUPABASE_URL=https://your-project.supabase.co
NEXT_PUBLIC_SUPABASE_ANON_KEY=your-anon-key
SUPABASE_SERVICE_KEY=your-service-key
SUPABASE_DB_BRANCH=production

# GitHub App (Production)
GITHUB_APP_ID=prod-app-id
GITHUB_APP_PRIVATE_KEY="-----BEGIN PRIVATE KEY-----\n..."
# etc...
```

## GitHub App Configuration

### Development App
- **Name**: Synapse Dev
- **Webhook URL**: `https://synapse-dev.supabase.co/functions/v1/github-webhook`
- **Setup URL**: `https://synapse-dev.supabase.co/functions/v1/github-setup`
- **Install on**: Test repositories only

### Production App  
- **Name**: Synapse
- **Webhook URL**: `https://synapse-prod.supabase.co/functions/v1/github-webhook`
- **Setup URL**: `https://synapse-prod.supabase.co/functions/v1/github-setup`
- **Install on**: Real user repositories

## Vercel Configuration

### Project Setup
1. **Import Repository**: Connect GitHub repo to Vercel
2. **Production Branch**: Set to `main`
3. **Development Previews**: Enable for `develop` branch

### Build Settings
```json
{
  "buildCommand": "npm run build",
  "outputDirectory": ".next",
  "installCommand": "npm ci",
  "devCommand": "npm run dev"
}
```

### Environment Variables (Vercel)
- **Production**: Set all prod environment variables
- **Preview (develop)**: Set all dev environment variables  
- **Development**: Use `.env.local`

## Database Migration Strategy (Branching 2.0 Workflow)

### 2025 Workflow Options

**Option 1: Code-First (Recommended for Synapse)**
```bash
# 1. Make schema changes locally
# Edit supabase/migrations/*.sql or use supabase CLI

# 2. Test in development branch
supabase db push --branch development

# 3. Generate migration from changes
supabase db diff --file=feature_name --branch development

# 4. Commit migration to Git
git add supabase/migrations/
git commit -m "feat: add new feature schema"

# 5. CI/CD promotes to production
git push origin main  # Triggers production deployment
```

**Option 2: Dashboard-First (Available in 2025)**
```bash
# 1. Make changes in Supabase Dashboard (development branch)
# Use SQL Editor, Table Editor, etc.

# 2. Pull changes to local code
supabase db diff --file=feature_name --branch development

# 3. Review generated migration
# Check supabase/migrations/timestamp_feature_name.sql

# 4. Commit and deploy
git add supabase/migrations/
git commit -m "feat: pull dashboard changes"
```

### Branch Management
```bash
# Link to your project
supabase link --project-ref <your-project-ref>

# Work with development branch
supabase db push --branch development

# Check branch status
supabase branches list

# Merge branch (via Dashboard or CLI)
# Dashboard: Branches > Select branch > Merge to main
```

## Deployment Workflow

### Development Workflow
1. **Create feature branch** from `develop`
2. **Push changes** → Vercel creates preview deployment
3. **Test with dev environment** (dev Supabase + GitHub App)
4. **Merge to develop** → Updates dev environment

### Production Deployment  
1. **Merge develop → main** (via PR)
2. **Vercel auto-deploys** to production
3. **Run production migrations** (if needed)
4. **Verify with production environment**

## Environment Switching

### Local Development
```bash
# Use development environment
cp .env.development .env.local
npm run dev

# Or use production environment (careful!)
cp .env.production .env.local  
npm run dev
```

### Supabase Functions
```bash
# Deploy to development
supabase functions deploy --project-ref <dev-ref>

# Deploy to production  
supabase functions deploy --project-ref <prod-ref>
```

## Testing Strategy

### Development Environment
- **Unit Tests**: `npm run test`
- **Integration Tests**: Against dev Supabase
- **E2E Tests**: Against dev GitHub App
- **Load Testing**: Safe to break things

### Production Environment
- **Monitoring**: Error tracking and performance
- **Health Checks**: Automated endpoint monitoring
- **Rollback**: Quick revert via Vercel
- **Backup**: Daily database backups

## Security Considerations

### Environment Isolation
- **No cross-contamination**: Dev and prod completely separate
- **Different secrets**: All keys and tokens unique per environment
- **Access control**: Prod access restricted to core team

### Secret Management
- **Development**: `.env.local` (gitignored)
- **Production**: Vercel environment variables
- **Supabase**: Project-specific secrets
- **Rotation**: Regular key rotation for production

## Monitoring & Observability

### Development
- **Console logging**: Verbose logging for debugging
- **Error tracking**: Basic error capture
- **Performance**: Development-friendly timing

### Production
- **Error tracking**: Sentry or similar
- **Performance monitoring**: Vercel analytics
- **Database monitoring**: Supabase metrics
- **Uptime monitoring**: External service checks

## Quick Reference

### Useful Commands
```bash
# Check current Supabase project
supabase projects list

# Switch environments
supabase link --project-ref <project-ref>

# Deploy functions to current project
supabase functions deploy

# Run migrations
supabase db push

# Generate new migration
supabase db diff --file=migration_name

# Reset local database (development only!)
supabase db reset
```

### Environment URLs
- **Dev Frontend**: `https://synapse-git-develop-yourname.vercel.app`
- **Prod Frontend**: `https://synapse.yourdomain.com` 
- **Dev Supabase**: `https://synapse-dev.supabase.co`
- **Prod Supabase**: `https://synapse-prod.supabase.co`