# Synapse Development Setup

## Quick Start

```bash
# 1. Clone and setup
git clone <repo-url>
cd synapse
./scripts/setup-dev.sh

# 2. Start development
npm run dev

# 3. Test GitHub integration
open test-interface.html
```

## Environment Strategy

**Single Supabase Project with Branches** (Recommended 2025 approach):
- **Development**: `develop` branch → Supabase development branch + Vercel preview
- **Production**: `main` branch → Supabase main branch + Vercel production

**Benefits:**
- Cost-effective single project
- Easy migration between environments
- Git-aligned branch management
- Automatic environment sync

## Development Workflow

### 1. Feature Development
```bash
# Start from develop branch
git checkout develop
git pull origin develop
git checkout -b feature/new-feature

# Make changes and test locally
npm run dev

# Push for preview deployment
git push origin feature/new-feature
```

### 2. Environment Variables

**Development** (`.env.local`):
```env
# Supabase
NEXT_PUBLIC_SUPABASE_URL=https://your-project.supabase.co
NEXT_PUBLIC_SUPABASE_ANON_KEY=your-dev-anon-key
SUPABASE_SERVICE_KEY=your-dev-service-key

# GitHub App (Development)
GITHUB_APP_ID=dev-app-id
GITHUB_APP_PRIVATE_KEY="-----BEGIN PRIVATE KEY-----..."
GITHUB_WEBHOOK_SECRET=dev-webhook-secret

# AI Services
ASSEMBLYAI_API_KEY=...
GEMINI_API_KEY=...
OPENAI_API_KEY=...
ANTHROPIC_API_KEY=...
```

**Production** (Vercel Environment Variables):
- Same structure with production keys
- Set via Vercel dashboard or CLI

### 3. Database Management

**Supabase Branching 2.0 Workflow:**
```bash
# Link to your project
supabase link --project-ref <your-project-ref>

# Create development branch (one-time)
supabase branches create development --persistent

# Apply schema changes
supabase db push --branch development

# Generate migration from changes
supabase db diff --file=feature_name --branch development

# Commit migration
git add supabase/migrations/
git commit -m "feat: add feature schema"
```

## GitHub App Configuration

### Development App
- **Name**: Synapse Dev
- **Webhook URL**: `https://your-project.supabase.co/functions/v1/github-webhook`
- **Setup URL**: `https://your-project.supabase.co/functions/v1/github-setup`
- **Permissions**: Contents R/W, Issues R/W, PRs Read, Metadata Read

### Testing GitHub Integration

1. **Deploy Edge Functions**:
   ```bash
   # Set secrets
   supabase secrets set GH_APP_ID=<dev-app-id>
   supabase secrets set GH_PRIVATE_KEY="<dev-private-key>"
   supabase secrets set GH_WEBHOOK_SECRET=<dev-webhook-secret>
   
   # Deploy functions
   supabase functions deploy github-webhook
   supabase functions deploy github-setup
   supabase functions deploy github-api
   ```

2. **Test with HTML Interface**:
   ```bash
   open test-interface.html
   ```

3. **Verify Database**:
   ```sql
   -- Check webhook events
   SELECT event_type, delivery_id, created_at 
   FROM github_events ORDER BY created_at DESC;
   
   -- Check installations
   SELECT * FROM github_installations;
   ```

## Next.js Application Setup

### 1. Initialize Project
```bash
npx create-next-app@latest synapse --typescript --tailwind --app
cd synapse

# Install dependencies
npm install @supabase/supabase-js @supabase/auth-helpers-nextjs
npm install @radix-ui/react-* # shadcn components
npm install @octokit/rest @octokit/webhooks
```

### 2. Project Structure
```
src/
├── app/                    # App Router (Next.js 13+)
│   ├── layout.tsx         # Root layout
│   ├── page.tsx           # Dashboard
│   ├── auth/              # Authentication pages
│   ├── project/           # Project pages
│   └── api/               # API routes
├── components/            # React components
│   ├── ui/                # shadcn/ui components
│   ├── dashboard/         # Dashboard components
│   └── project/           # Project components
├── lib/                   # Utilities
│   ├── supabase.ts       # Supabase client
│   ├── github.ts         # GitHub integration
│   └── utils.ts          # Helper functions
└── types/                # TypeScript types
```

## Testing Strategy

### Local Testing
```bash
# Unit tests
npm run test

# Integration tests (requires dev database)
npm run test:integration

# E2E tests (requires running app)
npm run test:e2e
```

### GitHub Integration Testing
1. Use `test-interface.html` for manual testing
2. Install GitHub App on test repositories
3. Verify webhook events in Supabase logs
4. Test file read/write operations

## Troubleshooting

### Common Issues

**Webhook not receiving events:**
- Verify webhook URL in GitHub App settings
- Check webhook secret matches environment variable
- Look at GitHub App → Advanced → Recent Deliveries

**Database connection issues:**
- Verify Supabase project reference: `supabase projects list`
- Check environment variables are set correctly
- Ensure RLS policies allow your user access

**Authentication problems:**
- GitHub App private key format (ensure proper newlines)
- App ID correctness
- Installation permissions scope

### Debug Commands
```bash
# Check Supabase status
supabase status

# Verify environment
echo $GITHUB_APP_ID

# Test Supabase connection
supabase db ping

# View function logs
supabase functions logs github-webhook
```

## Production Deployment

### 1. Prepare Production
```bash
# Merge to main for production deployment
git checkout main
git merge develop
git push origin main
```

### 2. Production Checklist
- [ ] Production GitHub App created and configured
- [ ] Vercel production environment variables set
- [ ] Supabase production branch configured
- [ ] Health checks and monitoring enabled
- [ ] Security review completed
- [ ] Performance testing passed

### 3. Post-Deploy Verification
- [ ] GitHub App installation working
- [ ] Webhook events received
- [ ] File operations successful
- [ ] AI pipeline processing documents
- [ ] User authentication functional

## Resources

- [Supabase Branching Guide](https://supabase.com/docs/guides/cli/branching)
- [Vercel Environment Variables](https://vercel.com/docs/concepts/projects/environment-variables)
- [GitHub App Development](https://docs.github.com/en/developers/apps/building-github-apps)
- [Next.js App Router](https://nextjs.org/docs/app)
- [shadcn/ui Components](https://ui.shadcn.com/docs)