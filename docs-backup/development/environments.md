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

## Supabase Setup (Recommended: Single Project + Branches)

### 1. Create Single Project

```bash
# Single project with branches
Project Name: synapse
Region: EU (Frankfurt)
Database Password: [secure-password]

# Create branches
supabase db branch create development
supabase db branch create production
```

### Benefits of Supabase Branches
- ✅ **Cost effective**: One project vs two projects
- ✅ **Easy migrations**: Promote changes dev → prod
- ✅ **Consistent types**: TypeScript types stay in sync
- ✅ **Better workflow**: Built-in branch promotion
- ✅ **Simpler management**: One dashboard, one billing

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

## Database Migration Strategy

### Schema Synchronization
```bash
# 1. Apply changes to development first
supabase db push --project-ref <dev-project-ref>

# 2. Test thoroughly in development

# 3. Generate migration
supabase db diff --file=new_feature --project-ref <dev-project-ref>

# 4. Apply to production (via CI/CD)
supabase db push --project-ref <prod-project-ref>
```

### Supabase CLI Setup
```bash
# Link to development
supabase link --project-ref <dev-project-ref>

# Switch projects as needed
supabase projects list
supabase link --project-ref <prod-project-ref>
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