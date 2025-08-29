# CI/CD Pipeline & Deployment

## Overview

Automated deployment pipeline using GitHub Actions + Vercel + Supabase.

```mermaid
graph LR
    A[Feature Branch] --> B[develop]
    B --> C[Preview Deploy]
    C --> D[Integration Tests]
    D --> E[Manual QA]
    E --> F[main branch]
    F --> G[Production Deploy]
    G --> H[Health Checks]
```

## GitHub Actions Workflow

### `.github/workflows/ci.yml`

```yaml
name: CI/CD Pipeline

on:
  push:
    branches: [main, develop]
  pull_request:
    branches: [main, develop]

jobs:
  test:
    runs-on: ubuntu-latest
    steps:
      - uses: actions/checkout@v4
      
      - name: Setup Node.js
        uses: actions/setup-node@v4
        with:
          node-version: '18'
          cache: 'npm'
          
      - name: Install dependencies
        run: npm ci
        
      - name: Run linting
        run: npm run lint
        
      - name: Run type checking
        run: npm run type-check
        
      - name: Run unit tests
        run: npm run test
        
      - name: Build application
        run: npm run build

  deploy-functions:
    runs-on: ubuntu-latest
    if: github.ref == 'refs/heads/main' || github.ref == 'refs/heads/develop'
    needs: test
    steps:
      - uses: actions/checkout@v4
      
      - name: Setup Supabase CLI
        uses: supabase/setup-cli@v1
        
      - name: Deploy to Development
        if: github.ref == 'refs/heads/develop'
        run: |
          supabase functions deploy --project-ref ${{ secrets.SUPABASE_DEV_REF }}
        env:
          SUPABASE_ACCESS_TOKEN: ${{ secrets.SUPABASE_ACCESS_TOKEN }}
          
      - name: Deploy to Production
        if: github.ref == 'refs/heads/main'
        run: |
          supabase functions deploy --project-ref ${{ secrets.SUPABASE_PROD_REF }}
        env:
          SUPABASE_ACCESS_TOKEN: ${{ secrets.SUPABASE_ACCESS_TOKEN }}

  database-migrations:
    runs-on: ubuntu-latest
    if: github.ref == 'refs/heads/main'
    needs: test
    steps:
      - uses: actions/checkout@v4
      
      - name: Setup Supabase CLI
        uses: supabase/setup-cli@v1
        
      - name: Run Production Migrations
        run: |
          supabase db push --project-ref ${{ secrets.SUPABASE_PROD_REF }}
        env:
          SUPABASE_ACCESS_TOKEN: ${{ secrets.SUPABASE_ACCESS_TOKEN }}

  health-check:
    runs-on: ubuntu-latest
    if: github.ref == 'refs/heads/main'
    needs: [deploy-functions, database-migrations]
    steps:
      - name: Health Check
        run: |
          curl -f https://synapse-prod.supabase.co/functions/v1/health || exit 1
          curl -f https://synapse.yourdomain.com/api/health || exit 1
```

### Required GitHub Secrets

```bash
# Supabase
SUPABASE_ACCESS_TOKEN=<your-supabase-access-token>
SUPABASE_DEV_REF=<dev-project-reference>
SUPABASE_PROD_REF=<prod-project-reference>

# Optional: Slack notifications
SLACK_WEBHOOK_URL=<deployment-notifications>
```

## Vercel Configuration

### `vercel.json`

```json
{
  "framework": "nextjs",
  "buildCommand": "npm run build",
  "devCommand": "npm run dev",
  "installCommand": "npm ci",
  "functions": {
    "pages/api/**/*.js": {
      "maxDuration": 30
    }
  },
  "headers": [
    {
      "source": "/api/(.*)",
      "headers": [
        {
          "key": "Access-Control-Allow-Origin", 
          "value": "*"
        }
      ]
    }
  ],
  "rewrites": [
    {
      "source": "/health",
      "destination": "/api/health"
    }
  ]
}
```

### Environment Variables (Vercel Dashboard)

**Production Environment:**
```
NEXT_PUBLIC_SUPABASE_URL=https://synapse-prod.supabase.co
NEXT_PUBLIC_SUPABASE_ANON_KEY=prod_anon_key
SUPABASE_SERVICE_KEY=prod_service_key
GITHUB_APP_ID=prod_app_id
GITHUB_APP_PRIVATE_KEY="-----BEGIN PRIVATE KEY-----..."
```

**Preview Environment (develop branch):**
```
NEXT_PUBLIC_SUPABASE_URL=https://synapse-dev.supabase.co
NEXT_PUBLIC_SUPABASE_ANON_KEY=dev_anon_key
SUPABASE_SERVICE_KEY=dev_service_key
GITHUB_APP_ID=dev_app_id
GITHUB_APP_PRIVATE_KEY="-----BEGIN PRIVATE KEY-----..."
```

## Deployment Process

### 1. Feature Development

```bash
# Create feature branch
git checkout develop
git pull origin develop
git checkout -b feature/new-feature

# Develop and test locally
npm run dev

# Commit and push
git add .
git commit -m "feat: add new feature"
git push origin feature/new-feature

# Create PR to develop
gh pr create --base develop --title "Add new feature"
```

### 2. Development Deployment

```bash
# Merge to develop triggers:
# ✅ Vercel preview deployment
# ✅ Supabase functions deployment (dev)
# ✅ Integration tests run

# Test at: https://synapse-git-develop-yourname.vercel.app
```

### 3. Production Deployment

```bash
# Create production PR
gh pr create --base main --head develop --title "Release: v1.2.3"

# Merge to main triggers:
# ✅ Run full test suite
# ✅ Deploy Supabase functions (prod)
# ✅ Run database migrations
# ✅ Deploy to Vercel production
# ✅ Health checks
# ✅ Slack notification
```

## Rollback Strategy

### Vercel Rollback
```bash
# Via Vercel CLI
vercel --prod rollback

# Or via Vercel Dashboard
# Deployments → Previous deployment → Promote
```

### Database Rollback
```bash
# Generate rollback migration
supabase db diff --file=rollback_feature --project-ref <prod-ref>

# Edit migration to reverse changes
# Deploy rollback
supabase db push --project-ref <prod-ref>
```

### Supabase Functions Rollback
```bash
# Revert to previous commit
git revert <commit-hash>
git push origin main

# Or deploy previous version
git checkout <previous-commit>
supabase functions deploy --project-ref <prod-ref>
git checkout main
```

## Monitoring & Alerts

### Health Check Endpoints

**Frontend Health Check** (`pages/api/health.js`):
```javascript
export default function handler(req, res) {
  return res.status(200).json({
    status: 'healthy',
    timestamp: new Date().toISOString(),
    version: process.env.VERCEL_GIT_COMMIT_SHA,
    environment: process.env.NODE_ENV
  });
}
```

**Supabase Function Health Check**:
```typescript
// supabase/functions/health/index.ts
Deno.serve(async (req) => {
  return new Response(JSON.stringify({
    status: 'healthy',
    timestamp: new Date().toISOString(),
    functions: ['github-webhook', 'github-setup', 'github-api']
  }), {
    headers: { 'Content-Type': 'application/json' }
  });
});
```

### Monitoring Setup

**Uptime Monitoring** (UptimeRobot, Pingdom, etc.):
- `https://synapse.yourdomain.com/health`
- `https://synapse-prod.supabase.co/functions/v1/health`
- Alert on 3 consecutive failures

**Error Tracking** (Sentry):
```javascript
// next.config.js
const { withSentryConfig } = require('@sentry/nextjs');

module.exports = withSentryConfig({
  // Next.js config
}, {
  silent: true,
  org: 'your-org',
  project: 'synapse',
});
```

## Deployment Checklist

### Pre-Production Checklist
- [ ] All tests passing in CI
- [ ] Feature tested in development environment
- [ ] Database migrations reviewed
- [ ] Environment variables updated
- [ ] Security review completed
- [ ] Performance impact assessed

### Post-Production Checklist
- [ ] Health checks passing
- [ ] Error rates normal
- [ ] Performance metrics stable
- [ ] User feedback monitored
- [ ] Backup verification complete

## Emergency Procedures

### Production Incident Response
1. **Immediate**: Rollback if severe issues
2. **Investigate**: Check logs in Vercel + Supabase
3. **Communicate**: Update status page + team notifications
4. **Fix**: Develop hotfix on emergency branch
5. **Deploy**: Fast-track hotfix through minimal CI
6. **Monitor**: Verify fix and stability

### Hotfix Deployment
```bash
# Create hotfix branch from main
git checkout main
git checkout -b hotfix/critical-fix

# Make minimal fix
# Test locally
# Push and create urgent PR
git push origin hotfix/critical-fix
gh pr create --base main --title "HOTFIX: Critical issue"

# Merge and deploy immediately
```

## Performance Optimization

### Build Optimization
```json
{
  "experimental": {
    "optimizeCss": true,
    "optimizeImages": true
  },
  "images": {
    "domains": ["github.com", "avatars.githubusercontent.com"]
  },
  "compiler": {
    "removeConsole": {
      "exclude": ["error"]
    }
  }
}
```

### Supabase Function Optimization
- Keep functions lightweight
- Use connection pooling
- Cache frequently accessed data
- Monitor function execution time