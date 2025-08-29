# Vercel Setup Guide for Synapse

## Overview

Vercel provides automatic deployment from your GitHub repository with environment-specific configurations for development and production.

```
GitHub Repo → Vercel → Automatic Deployments
├── main branch      → Production deployment
├── develop branch   → Preview deployment  
└── feature branches → Preview deployments
```

## Step-by-Step Vercel Setup

### 1. Create Vercel Account & Import Project

1. **Go to [vercel.com](https://vercel.com)** and sign up with GitHub
2. **Click "Add New"** → **"Project"**
3. **Import your Synapse repository**
4. **Configure project settings**:
   - **Project Name**: `synapse`
   - **Framework Preset**: Next.js (auto-detected)
   - **Root Directory**: `./` (leave default)
   - **Build Command**: `npm run build` (auto-detected)
   - **Output Directory**: `.next` (auto-detected)
   - **Install Command**: `npm ci` (auto-detected)

### 2. Configure Branch Settings

1. **Go to Project Settings** → **Git**
2. **Production Branch**: Set to `main`
3. **Enable Preview Deployments**: ✅ Checked
4. **Auto-expose System Environment Variables**: ✅ Checked

**Result**: 
- `main` branch deployments go to production URL
- `develop` branch creates preview deployments  
- Feature branches create temporary preview URLs

### 3. Environment Variables Configuration

Navigate to **Project Settings** → **Environment Variables**

#### Required Variables for All Environments

**Supabase Configuration**:
```
NEXT_PUBLIC_SUPABASE_URL          → https://your-project.supabase.co
NEXT_PUBLIC_SUPABASE_ANON_KEY     → your-anon-key (same for all branches)
SUPABASE_SERVICE_KEY              → your-service-key (same for all branches)
```

**GitHub App Configuration** (Different for each environment):

**Development** (`develop` branch previews):
```
GITHUB_APP_ID                     → your-dev-app-id
GITHUB_APP_PRIVATE_KEY            → "-----BEGIN PRIVATE KEY-----\n...\n-----END PRIVATE KEY-----"
GITHUB_WEBHOOK_SECRET             → your-dev-webhook-secret  
GITHUB_CLIENT_ID                  → your-dev-client-id
GITHUB_CLIENT_SECRET              → your-dev-client-secret
```

**Production** (`main` branch):
```
GITHUB_APP_ID                     → your-prod-app-id
GITHUB_APP_PRIVATE_KEY            → "-----BEGIN PRIVATE KEY-----\n...\n-----END PRIVATE KEY-----"
GITHUB_WEBHOOK_SECRET             → your-prod-webhook-secret
GITHUB_CLIENT_ID                  → your-prod-client-id  
GITHUB_CLIENT_SECRET              → your-prod-client-secret
```

#### AI Services (Same for all environments)
```
ASSEMBLYAI_API_KEY                → your-assemblyai-key
GEMINI_API_KEY                    → your-gemini-key
OPENAI_API_KEY                    → your-openai-key
ANTHROPIC_API_KEY                 → your-anthropic-key
```

#### Optional Services
```
UPSTASH_REDIS_URL                 → your-redis-url (optional)
UPSTASH_REDIS_TOKEN               → your-redis-token (optional)
SENTRY_DSN                        → your-sentry-dsn (optional)
```

### 4. Setting Environment Variables in Vercel

For each variable:

1. **Click "Add New"**
2. **Enter variable name** (e.g., `NEXT_PUBLIC_SUPABASE_URL`)
3. **Enter value**
4. **Select environments**:
   - ✅ **Production** (for main branch)
   - ✅ **Preview** (for develop branch)  
   - ✅ **Development** (for local `vercel dev`)
5. **Click "Save"**

**Special Notes**:
- **Client-side variables**: Must start with `NEXT_PUBLIC_`
- **Private keys**: Use quotes and preserve newlines with `\n`
- **Branch-specific**: Use different GitHub App IDs for dev/prod

### 5. Domain Configuration

#### Production Domain
1. **Go to Project Settings** → **Domains**
2. **Add your custom domain**: `synapse.yourdomain.com`
3. **Follow DNS setup instructions**
4. **Enable HTTPS** (automatic with Vercel)

#### Preview Domains
- **Automatic URLs** for each deployment:
  - Production: `synapse.vercel.app`
  - Develop: `synapse-git-develop-yourname.vercel.app`
  - Features: `synapse-git-feature-name-yourname.vercel.app`

### 6. Build & Output Configuration

Create `vercel.json` in your project root:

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
        },
        {
          "key": "Access-Control-Allow-Methods", 
          "value": "GET, POST, PUT, DELETE, OPTIONS"
        },
        {
          "key": "Access-Control-Allow-Headers",
          "value": "Content-Type, Authorization"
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

### 7. Deployment Workflow

#### Automatic Deployments

**Development Flow**:
```bash
# Work on feature
git checkout develop
git checkout -b feature/new-feature

# Push to GitHub
git push origin feature/new-feature

# Result: Vercel creates preview deployment
# URL: synapse-git-feature-new-feature-yourname.vercel.app
```

**Development Integration**:
```bash
# Merge to develop
git checkout develop  
git merge feature/new-feature
git push origin develop

# Result: Updates develop preview deployment
# URL: synapse-git-develop-yourname.vercel.app
```

**Production Deployment**:
```bash
# Deploy to production
git checkout main
git merge develop
git push origin main

# Result: Production deployment
# URL: synapse.vercel.app (or your custom domain)
```

#### Manual Deployments

Use Vercel CLI for manual control:

```bash
# Install Vercel CLI
npm i -g vercel

# Login to Vercel
vercel login

# Link project  
vercel link

# Deploy to preview
vercel

# Deploy to production
vercel --prod
```

### 8. Monitoring & Logs

#### Vercel Dashboard Features

1. **Deployments**: View all deployments and their status
2. **Functions**: Monitor API route performance  
3. **Analytics**: Traffic and performance metrics
4. **Logs**: Real-time deployment and runtime logs
5. **Integrations**: Connect to monitoring tools

#### Viewing Logs

1. **Build Logs**: Available during deployment
2. **Function Logs**: Real-time logs from API routes
3. **Edge Logs**: CDN and edge function logs

#### Performance Monitoring

- **Core Web Vitals**: Automatic performance tracking
- **Function Duration**: API route execution times
- **Bandwidth Usage**: Data transfer metrics
- **Build Times**: Deployment performance

### 9. Environment Sync

Keep your local development in sync with Vercel:

```bash
# Pull environment variables from Vercel
vercel env pull .env.local

# This downloads development environment variables
# Never commits these to Git
```

### 10. Common Issues & Solutions

#### Build Failures
```bash
# Issue: Environment variables not available during build
# Solution: Ensure NEXT_PUBLIC_ prefix for client-side variables

# Issue: TypeScript errors during build  
# Solution: Fix type errors before deployment

# Issue: Missing dependencies
# Solution: Ensure all dependencies in package.json
```

#### Environment Variable Issues
```bash
# Issue: Variables not updating
# Solution: Redeploy after changing environment variables

# Issue: Private keys with newlines
# Solution: Use quotes and \n for line breaks in Vercel dashboard

# Issue: Client-side variables not accessible
# Solution: Add NEXT_PUBLIC_ prefix
```

#### Domain & SSL Issues
```bash
# Issue: Custom domain not working
# Solution: Check DNS configuration in domain provider

# Issue: SSL certificate problems  
# Solution: Wait 24-48 hours for automatic provisioning

# Issue: Redirects not working
# Solution: Configure rewrites in vercel.json
```

## Testing Your Setup

### 1. Test Development Deployment
```bash
git push origin develop
# Check: https://synapse-git-develop-yourname.vercel.app
# Verify: Environment variables working
# Test: GitHub App integration with dev app
```

### 2. Test Production Deployment  
```bash
git push origin main
# Check: https://synapse.vercel.app
# Verify: Production environment variables  
# Test: GitHub App integration with prod app
```

### 3. Test Environment Variables
```bash
# In your Next.js app, create a test API route:
// pages/api/test-env.js
export default function handler(req, res) {
  res.json({
    supabase_url: process.env.NEXT_PUBLIC_SUPABASE_URL,
    has_github_app_id: !!process.env.GITHUB_APP_ID,
    has_service_key: !!process.env.SUPABASE_SERVICE_KEY
  });
}

# Visit: your-deployment-url/api/test-env
# Should show environment-specific values
```

## Success Checklist

- ✅ **Project imported** and connected to GitHub
- ✅ **Branch configuration** set (main = production, develop = preview)
- ✅ **Environment variables** configured for both environments
- ✅ **Domain setup** completed (optional but recommended)
- ✅ **Build configuration** optimized (vercel.json)
- ✅ **Automatic deployments** working from Git pushes
- ✅ **Preview deployments** working from feature branches
- ✅ **Environment sync** set up with Vercel CLI
- ✅ **Monitoring** enabled and accessible

## Quick Reference Commands

```bash
# Vercel CLI essentials
vercel login                    # Authenticate with Vercel
vercel link                     # Link local project to Vercel project
vercel env pull .env.local      # Download dev environment variables
vercel                          # Deploy to preview
vercel --prod                   # Deploy to production
vercel logs                     # View recent logs
vercel domains                  # Manage domains
```

Your Vercel setup is now ready for professional development and deployment! 🚀