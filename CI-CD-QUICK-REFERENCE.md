# 🚀 CI/CD Quick Reference Card

## 📋 Essential Setup Checklist

- [ ] Run `./scripts/setup-dev.sh`
- [ ] Set GitHub secrets (see below)  
- [ ] Enable Supabase GitHub integration
- [ ] Test with a feature branch

## 🔑 Required GitHub Secrets

```bash
Repository Settings → Secrets → Actions:

SUPABASE_PROJECT_REF=your-project-ref
SUPABASE_ACCESS_TOKEN=sbp_your-access-token  
SUPABASE_ANON_KEY=your-anon-key
SLACK_WEBHOOK_URL=https://hooks.slack.com/... (optional)
```

## 🌿 Branch Strategy at a Glance

| Git Branch | Supabase Branch | Auto-Deploy | Purpose |
|------------|-----------------|-------------|---------|
| `main` | production | ✅ | Live users |
| `develop` | development | ✅ | Stable testing |
| `feature/xyz` | `pr-{number}` | ✅ | Isolated development |

## ⚡ Quick Commands

```bash
# 🆕 Start new feature
git checkout develop
git checkout -b feature/my-awesome-feature
git push origin feature/my-awesome-feature  # → Creates preview environment

# 🗄️ Add database changes  
supabase migration new add_awesome_table
# Edit the migration file
git add . && git commit -m "feat: add awesome table"
git push  # → Applies to preview environment

# 🔄 Merge to development
# Create PR to develop → Auto-deploys after merge

# 🚀 Deploy to production  
# Create PR from develop to main → Auto-deploys after merge
```

## 🎯 What Happens Automatically

### When you push to a feature branch:
- ✅ Tests run (lint, type-check, build)
- ✅ Preview Supabase branch created (`pr-{number}`)
- ✅ Database migrations applied to preview
- ✅ Functions deployed to preview
- ✅ PR comment with preview environment details

### When you merge to develop:
- ✅ Development Supabase branch updated
- ✅ Migrations applied to development database
- ✅ Functions deployed to development environment

### When you merge to main:
- ✅ Production Supabase branch updated
- ✅ Migrations applied to production database  
- ✅ Functions deployed to production
- ✅ Health checks run
- ✅ Slack notification (if configured)

## 🚨 Emergency Procedures

### Pipeline Failing?
```bash
# 1. Check GitHub Actions logs
GitHub Repository → Actions tab

# 2. Verify secrets are set
Repository Settings → Secrets

# 3. Test locally
npm run lint && npm run build
supabase status
```

### Supabase Branch Issues?
```bash
# List all branches
supabase branches list

# Manual branch creation
supabase branches create pr-123 --project-ref YOUR-REF

# Manual migration
supabase db push --project-ref YOUR-REF --branch pr-123
```

### Migration Problems?
```bash
# Check migration files
supabase migration list

# Reset local and retry
supabase db reset
supabase db push

# Create new migration
supabase migration new fix_migration_issue
```

## 🔗 Environment URLs

```bash
# Production
https://YOUR-PROJECT-REF.supabase.co

# Development
https://development-YOUR-PROJECT-REF.supabase.co

# Preview (example for PR #123)
https://pr-123-YOUR-PROJECT-REF.supabase.co
```

## 💡 Pro Tips

1. **Feature branches automatically get preview environments** - no manual setup needed!

2. **PR comments include preview URLs** - share with stakeholders for review

3. **Preview branches auto-cleanup** when PRs are closed - no resource waste

4. **Development environment is always stable** - safe for integration testing

5. **Production deploys only from main** - no accidental deployments

6. **All environments isolated** - test database changes safely

---

**🆘 Need Help?** Check the full README or create an issue!