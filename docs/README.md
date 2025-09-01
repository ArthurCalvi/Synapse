# 📚 Synapse Documentation

## 🧭 Quick Navigation

### 📄 **Core Documents**
1. **[Product Requirements Document](./Synapse-PRD.md)** - Complete product specification
   - Vision, features, technical architecture
   - Implementation phases and timelines  
   - Business strategy and pricing
2. **[Customer Analysis](./Customer-Analysis.md)** - Target market and user personas

### 🔧 **Development Setup**
1. **[Development Setup Guide](./development/setup.md)** - Complete development environment setup
2. **[GitHub App Configuration](./development/github-app.md)** - Step-by-step GitHub integration
3. **[Environment Management](./development/environments.md)** - Supabase + Vercel workflow
4. **[Unified Authorization](./integrations/unified-auth.md)** - Security and access control

### 📁 **Code Examples**
- **[GitHub Integration Examples](../examples/github-integration/)** - TypeScript implementation examples

## 🚨 Common Issues → Quick Solutions

| Problem | Solution |
|---------|----------|
| 🔧 **Setup not working** | Follow [Setup Guide](./development/setup.md) |
| 🪝 **GitHub webhook issues** | Check [GitHub App Config](./development/github-app.md) |
| 🚀 **Deployment problems** | Review [Environment Guide](./development/environments.md) |
| 🌐 **Auth/permissions** | See [Unified Auth](./integrations/unified-auth.md) |

## 🎯 Documentation by Use Case

### 🚀 "I want to understand Synapse"
1. [Product Requirements](./Synapse-PRD.md) - What we're building and why
2. [Customer Analysis](./Customer-Analysis.md) - Who we're building for

### 🔧 "I want to start developing"  
1. [Development Setup](./development/setup.md) - Environment configuration
2. [GitHub App Guide](./development/github-app.md) - Integration setup
3. [Code Examples](../examples/github-integration/) - Implementation reference

### 🛡️ "I need security/architecture details"
1. [Technical Architecture](./Synapse-PRD.md#technical-architecture) - Database, infrastructure
2. [Unified Authorization](./integrations/unified-auth.md) - Security model

## ⚡ Quick Commands

```bash
# Setup & Development
./scripts/setup-dev.sh              # Complete environment setup
npm run dev                         # Start development server
open test-interface.html            # Test GitHub integration

# Supabase
supabase link --project-ref <ref>   # Connect to project
supabase db push --branch development  # Deploy to dev branch
supabase functions deploy           # Deploy edge functions

# Vercel  
vercel env pull .env.local          # Sync environment variables
vercel --prod                       # Deploy to production
```

## ✅ Development Checklist

**Phase 1 (GitHub Integration)**:
- [ ] GitHub App created and installed
- [ ] Webhook events received and processed
- [ ] File read/write operations working
- [ ] Supabase database connected
- [ ] Vercel deployments successful

**Phase 2 (Next.js Application)**:
- [ ] Authentication flow functional
- [ ] Project dashboard displaying repos
- [ ] Document editor with three-panel layout
- [ ] AI panel integration working

**Phase 3 (AI Pipeline)**:
- [ ] Document upload to Supabase Storage
- [ ] AI processing chain operational
- [ ] Alignment interface generating questions
- [ ] GitHub commits from approved changes

## 📂 Documentation Structure

The documentation has been streamlined to focus on essential information:

```
📂 docs/
├── 📄 README.md                    # This navigation file
├── 📄 Synapse-PRD.md              # Complete product specification
├── 📄 Customer-Analysis.md        # Target market and personas
├── 📂 development/                # Development setup and workflows
│   ├── setup.md                   # Complete development setup
│   ├── github-app.md              # GitHub App configuration  
│   ├── environments.md            # Supabase + Vercel workflow
│   ├── vercel-setup.md            # Vercel integration details
│   └── deployment.md              # CI/CD pipeline
├── 📂 integrations/               # External service integrations
│   └── unified-auth.md            # Authentication and authorization
└── 📄 SynapsePitchDeck.key        # Business presentation

📂 examples/                       # Code examples and templates
└── 📂 github-integration/         # GitHub integration code examples
    ├── webhook-handler.ts
    ├── setup-handler.ts
    └── api-handler.ts
```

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
   - Use `test-interface.html` for GitHub integration
   - Check environment variables with simple API routes
   - Verify database connectivity in Supabase dashboard

---

**📝 Note**: This documentation provides the essential information for understanding and developing Synapse. The [Product Requirements Document](./Synapse-PRD.md) is your single source of truth for the complete product specification.