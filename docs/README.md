# 📚 Synapse Documentation

## 🧭 How to Use This Documentation

### For Setup & Development
1. **Start here**: [Main README](../README.md) - Single source of truth for setup
2. **Having issues?** Check troubleshooting guides below
3. **Need implementation details?** Dive into specific folders

### For Understanding the Product
1. **[Product Requirements](./Synapse-PRD.md)** - What we're building and why
2. **[Architecture](./Architecture.md)** - How the system works
3. **[Business Strategy](./Business.md)** - Market positioning and pricing

## 🚨 Common Issues → Quick Solutions

| Problem | Solution |
|---------|----------|
| 🔧 **Setup not working** | Follow [Main README](../README.md) setup steps |
| 🪝 **GitHub webhook issues** | Check [GitHub Integration](./github-integration/README.md) |
| 🚀 **Vercel deployment failed** | See [Vercel Setup Guide](./development/vercel-setup.md) |
| 🗃️ **Database migration problems** | Follow practices in [AGENTS.md](../AGENTS.md) |
| 🌐 **Environment variables missing** | Review [Environment Setup](./development/environments.md) |

## 📁 Documentation Structure

```
📂 docs/
├── 📄 README.md (this file)        # Documentation navigation
├── 📄 Synapse-PRD.md              # Product requirements
├── 📄 Implementation-Plan.md       # Development roadmap
├── 📄 Architecture.md              # System overview
├── 📄 Business.md                  # Strategy & pricing
├── 📄 AI-Contract.md               # Living documentation concept
├── 📄 UI-Specs.md                  # Interface specifications
├── 📄 Ideal-Customer-Profile.md    # Target audience
├── 📂 github-integration/          # 🔥 Complete GitHub setup
│   ├── README.md                   # Step-by-step instructions
│   ├── webhook-handler.ts          # Event processing code
│   ├── setup-handler.ts            # Post-install flow
│   └── api-handler.ts              # Repository operations
├── 📂 development/                 # 🔧 Environment setup
│   ├── environments.md             # Supabase branching workflow
│   ├── vercel-setup.md             # Complete Vercel guide
│   └── deployment.md               # CI/CD pipeline
├── 📂 ai-pipeline/                 # 🤖 AI processing
│   └── overview.md                 # Document processing chain
├── 📂 database/                    # 🗃️ Database
│   └── schema.md                   # PostgreSQL structure
└── 📂 integrations/                # 🔗 External services
    └── unified-auth.md             # Authentication strategy
```

## 🎯 Documentation by Use Case

### 🚀 "I want to get started"
1. [Main README](../README.md) - Complete setup guide
2. [Implementation Plan](./Implementation-Plan.md) - Development phases

### 🔧 "I'm having setup issues"  
1. [GitHub Integration](./github-integration/README.md) - Webhook and app setup
2. [Vercel Setup Guide](./development/vercel-setup.md) - Deployment troubleshooting
3. [Environment Setup](./development/environments.md) - Supabase configuration

### 🧠 "I want to understand how it works"
1. [Product Requirements](./Synapse-PRD.md) - Core functionality
2. [Architecture](./Architecture.md) - System design
3. [AI Pipeline](./ai-pipeline/overview.md) - Document processing

### 💼 "I need business context"  
1. [Business Strategy](./Business.md) - Pricing and positioning
2. [Customer Profile](./Ideal-Customer-Profile.md) - Target market
3. [AI Contract Philosophy](./AI-Contract.md) - Core concept

### 👨‍💻 "I'm developing features"
1. [Database Schema](./database/schema.md) - Data structure
2. [UI Specifications](./UI-Specs.md) - Interface design
3. [Migration Best Practices](../AGENTS.md) - Development guidelines

## ⚡ Quick Commands

```bash
# Setup & Development
./scripts/setup-dev.sh              # Initial setup
npm run dev                         # Start development
open test-interface.html            # Test GitHub integration

# Supabase
supabase link --project-ref <ref>   # Connect to project
supabase db push --branch development  # Deploy to dev branch
supabase functions deploy           # Deploy all functions

# Vercel  
vercel env pull .env.local          # Sync environment variables
vercel --prod                       # Deploy to production
```

## ✅ Success Checklist

**Phase 1 (GitHub Integration)**:
- [ ] GitHub App installed and working
- [ ] Webhook events received
- [ ] Can read/write files via test interface  
- [ ] Vercel deployments successful
- [ ] Database migrations working

**Phase 2 (Next.js App)**:
- [ ] Authentication flow working
- [ ] Project dashboard functional
- [ ] Document upload working
- [ ] AI pipeline integrated

## 🆘 Still Stuck?

1. **Check the logs**:
   - Vercel: Dashboard → Functions → Logs
   - Supabase: Dashboard → Logs → Functions
   - GitHub: App settings → Advanced → Webhook deliveries

2. **Verify connections**:
   ```bash
   supabase status          # Check Supabase connection  
   vercel whoami           # Check Vercel authentication
   ```

3. **Test step by step**:
   - Use `test-interface.html` to isolate GitHub issues
   - Test environment variables with simple API routes
   - Check database connectivity in Supabase dashboard

---

**📝 Note**: The main [README](../README.md) is your single source of truth for setup. This documentation provides deeper context and troubleshooting.
