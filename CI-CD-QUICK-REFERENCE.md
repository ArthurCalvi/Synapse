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

## 📚 Complete Feature Development Workflow

### 🎯 Step-by-Step: From Idea to Production

#### **Step 1: Start New Feature Development**
```bash
# Always start from the latest develop branch
git checkout develop
git pull origin develop

# Create your feature branch (use descriptive names)
git checkout -b feature/ai-document-processing
git push origin feature/ai-document-processing
```

**🎉 What happens automatically:**
- GitHub Actions creates a **preview Supabase branch** (`pr-{number}`)
- You get a **completely isolated environment** for testing
- Database schema is copied from develop branch
- All Edge Functions are deployed to your preview environment

---

#### **Step 2: Develop & Test Your Feature**

**Add your code changes:**
```bash
# Make your code changes
# Edit files, add components, update logic...

# If you need database changes, create a migration:
supabase migration new add_document_processing_table
```

**Example migration file (`supabase/migrations/xxx_add_document_processing_table.sql`):**
```sql
-- Add new table for document processing
CREATE TABLE document_processing (
  id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
  filename TEXT NOT NULL,
  status TEXT NOT NULL CHECK (status IN ('pending', 'processing', 'completed', 'failed')),
  ai_result JSONB,
  created_at TIMESTAMP DEFAULT NOW()
);

-- Add index for performance  
CREATE INDEX idx_document_processing_status ON document_processing(status);
```

**Push changes to test in isolation:**
```bash
git add .
git commit -m "feat: add document processing with AI pipeline"
git push origin feature/ai-document-processing
```

**🔬 Testing in Complete Isolation:**
- Your changes deploy to: `https://pr-{number}-YOUR-PROJECT-REF.supabase.co`
- Database migrations apply **only** to your preview branch
- Test your feature without affecting anyone else
- Break things, experiment, iterate freely!

---

#### **Step 3: Create Pull Request for Review**

**Create PR to develop branch:**
1. Go to GitHub → Create Pull Request
2. Base: `develop` ← Compare: `feature/ai-document-processing`
3. Add description of what you built

**🤖 What happens automatically:**
- **Full test suite runs** (lint, type-check, build)
- **PR comment appears** with preview environment details
- **Team can review** your changes in isolated environment
- **No impact** on development or production environments

**Example PR comment you'll see:**
```
🚀 **Preview Environment Ready!**

Your changes have been deployed to a preview branch:
- **Database**: `pr-123` branch  
- **Preview URL**: Available once Vercel deployment completes

The preview environment includes:
- ✅ Database schema migrations
- ✅ Edge Functions  
- ✅ All your changes isolated from production
```

---

#### **Step 4: Integration Testing (Development Environment)**

**After PR approval, merge to develop:**
```bash
git checkout develop
git pull origin develop  # Gets your merged changes
```

**🔧 What happens automatically:**
- Your changes deploy to **development environment**
- Database migrations apply to `development` branch
- **Stable testing environment** for integration testing
- Team can test feature interactions together

**Development environment:** `https://development-YOUR-PROJECT-REF.supabase.co`

**Integration testing checklist:**
- ✅ Feature works with other team members' changes
- ✅ Database schema changes don't break existing features  
- ✅ Performance is acceptable under realistic load
- ✅ Edge cases and error handling work properly

---

#### **Step 5: Production Deployment**

**When ready for users, create PR to main:**
1. Create PR: `main` ← `develop`
2. Get final approval from team lead
3. Merge to main branch

**🚀 What happens automatically:**
- **Production deployment** to `https://YOUR-PROJECT-REF.supabase.co`
- Database migrations apply to **production database**  
- **Health checks** ensure everything is working
- **Slack notification** confirms successful deployment
- **Real users** can now use your feature!

```bash
# After merge, clean up your feature branch
git checkout develop
git branch -d feature/ai-document-processing
git push origin --delete feature/ai-document-processing
```

---

### 🛡️ **Isolation & Safety Explained**

#### **How Environments Stay Isolated:**

**Preview Environment (Your Feature Branch):**
- **Database**: Completely separate `pr-{number}` branch
- **Functions**: Deployed to isolated preview environment  
- **Data**: No real user data - safe to experiment
- **URL**: `pr-123-your-project.supabase.co`
- **Lifespan**: Created when PR opens, deleted when PR closes

**Development Environment:**
- **Database**: Persistent `development` branch
- **Functions**: Stable versions for integration testing
- **Data**: Test data that persists across features
- **URL**: `development-your-project.supabase.co`  
- **Purpose**: Integration testing with team

**Production Environment:**
- **Database**: The `main` production branch
- **Functions**: Only tested, approved code
- **Data**: Real user data - mission critical
- **URL**: `your-project.supabase.co`
- **Purpose**: Serving actual users

#### **Why This Isolation Matters:**

1. **🧪 Fearless Experimentation**: Break things in preview without consequences
2. **🔒 Data Safety**: Never accidentally modify production data
3. **👥 Team Collaboration**: Multiple developers work simultaneously without conflicts  
4. **🚀 Confident Deployments**: Every change is tested in production-like environment first
5. **⚡ Fast Iteration**: No waiting for shared environments or complex setup

---

### 💡 **Pro Development Tips**

**🎯 Feature Branch Naming:**
```bash
feature/user-authentication     # Good: clear purpose
feature/fix-login-bug          # Good: describes the fix
feature/awesome-stuff          # Bad: vague
```

**🗄️ Database Migration Best Practices:**
```bash
# Always test migrations in preview first
git push  # → Migration applies to preview branch
# Test your app, verify migration worked
# Then create PR to promote to development
```

**🔄 Keep Feature Branches Small:**
- Aim for **1-3 days of work** per feature branch
- **Single responsibility** - one feature per branch
- **Regular pushes** to get continuous feedback

**🧹 Clean Up Regularly:**
```bash
# List your branches
git branch -a

# Delete merged feature branches locally  
git branch -d feature/completed-feature

# Delete from GitHub (automatic after PR merge)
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