#!/bin/bash

# Synapse Development Environment Setup Script
# Run this after creating Supabase projects and GitHub Apps

set -e

echo "🚀 Setting up Synapse development environment..."

# Colors for output
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
NC='\033[0m' # No Color

# Function to print colored output
print_status() {
    echo -e "${BLUE}[INFO]${NC} $1"
}

print_success() {
    echo -e "${GREEN}[SUCCESS]${NC} $1"
}

print_warning() {
    echo -e "${YELLOW}[WARNING]${NC} $1"
}

print_error() {
    echo -e "${RED}[ERROR]${NC} $1"
}

# Check prerequisites
check_prerequisites() {
    print_status "Checking prerequisites..."
    
    # Check Node.js
    if ! command -v node &> /dev/null; then
        print_error "Node.js is not installed. Please install Node.js 18+ and try again."
        exit 1
    fi
    
    # Check npm
    if ! command -v npm &> /dev/null; then
        print_error "npm is not installed. Please install npm and try again."
        exit 1
    fi
    
    # Check Supabase CLI
    if ! command -v supabase &> /dev/null; then
        print_error "Supabase CLI is not installed. Install with: npm i -g supabase"
        exit 1
    fi
    
    # Check Vercel CLI (recommended for full-stack setup)
    if ! command -v vercel &> /dev/null; then
        print_warning "Vercel CLI not found. Install with: npm i -g vercel (recommended for full-stack deployment)"
    fi
    
    # Check gh CLI (optional but recommended)
    if ! command -v gh &> /dev/null; then
        print_warning "GitHub CLI not found. Install with: brew install gh (recommended)"
    fi
    
    print_success "Prerequisites check completed"
}

# Setup git branches
setup_branches() {
    print_status "Setting up git branches..."
    
    # Create develop branch if it doesn't exist
    if ! git show-ref --verify --quiet refs/heads/develop; then
        print_status "Creating develop branch..."
        git checkout -b develop
        git push -u origin develop
        print_success "Develop branch created and pushed"
    else
        print_status "Develop branch already exists"
    fi
    
    # Switch to develop branch
    git checkout develop
}

# Setup environment file
setup_env_file() {
    print_status "Setting up environment file..."
    
    if [ ! -f .env.local ]; then
        cp .env.example .env.local
        print_success "Created .env.local from .env.example"
        print_warning "Please edit .env.local with your actual values before proceeding"
    else
        print_warning ".env.local already exists"
    fi
}

# Install dependencies
install_dependencies() {
    print_status "Installing dependencies..."
    npm ci
    print_success "Dependencies installed"
}

# Setup Supabase (Single project with branches)
setup_supabase() {
    print_status "Supabase setup..."
    
    # Initialize local Supabase project if not exists
    if [ ! -f "supabase/config.toml" ]; then
        print_status "Initializing local Supabase project..."
        supabase init
        print_success "Local Supabase project initialized"
    else
        print_status "Supabase project already initialized"
    fi
    
    echo "Please provide your Supabase project details:"
    read -p "Project Reference ID: " PROJECT_REF
    
    if [ ! -z "$PROJECT_REF" ]; then
        print_status "Linking to Supabase project..."
        supabase link --project-ref $PROJECT_REF
        print_success "Linked to Supabase project"
        
        # Create persistent development branch (main branch already exists for production)
        print_status "Creating development branch..."
        supabase branches create development --persistent || print_warning "Development branch may already exist"
        print_success "Development branch ready"
        
        # Create and apply initial database schema
        print_status "Setting up database schema..."
        
        # Check if initial migration exists
        MIGRATION_FILE=$(find supabase/migrations -name "*initial_schema.sql" 2>/dev/null | head -n1)
        
        if [ -z "$MIGRATION_FILE" ]; then
            print_status "Creating initial migration from GitHub integration schema..."
            supabase migration new initial_schema
            
            # Find the newly created migration file
            MIGRATION_FILE=$(find supabase/migrations -name "*initial_schema.sql" | sort | tail -n1)
            
            # Copy schema from docs to migration file
            cat > "$MIGRATION_FILE" << 'EOF'
-- Enable UUID extension
CREATE EXTENSION IF NOT EXISTS "uuid-ossp";

-- GitHub installations
CREATE TABLE github_installations (
  id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
  installation_id BIGINT NOT NULL UNIQUE,
  account_login TEXT NOT NULL,
  account_type TEXT NOT NULL CHECK (account_type IN ('User', 'Organization')),
  account_id BIGINT NOT NULL,
  created_at TIMESTAMP DEFAULT NOW(),
  updated_at TIMESTAMP DEFAULT NOW()
);

-- GitHub repositories
CREATE TABLE github_repositories (
  id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
  installation_id UUID REFERENCES github_installations(id) ON DELETE CASCADE,
  repo_id BIGINT NOT NULL UNIQUE,
  full_name TEXT NOT NULL,
  name TEXT NOT NULL,
  private BOOLEAN NOT NULL DEFAULT FALSE,
  default_branch TEXT NOT NULL DEFAULT 'main',
  created_at TIMESTAMP DEFAULT NOW(),
  updated_at TIMESTAMP DEFAULT NOW()
);

-- Projects
CREATE TABLE projects (
  id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
  github_repository_id UUID REFERENCES github_repositories(id) ON DELETE CASCADE,
  name TEXT NOT NULL,
  status_path TEXT NOT NULL DEFAULT 'status.md',
  prd_path TEXT NOT NULL DEFAULT 'PRD.md',
  created_at TIMESTAMP DEFAULT NOW(),
  updated_at TIMESTAMP DEFAULT NOW()
);

-- Webhook events log
CREATE TABLE github_events (
  id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
  event_type TEXT NOT NULL,
  delivery_id TEXT UNIQUE,
  payload JSONB NOT NULL,
  processed BOOLEAN DEFAULT FALSE,
  created_at TIMESTAMP DEFAULT NOW()
);

-- Indexes
CREATE INDEX idx_installations_installation_id ON github_installations(installation_id);
CREATE INDEX idx_repositories_repo_id ON github_repositories(repo_id);
CREATE INDEX idx_events_type ON github_events(event_type);
CREATE INDEX idx_events_delivery ON github_events(delivery_id);
EOF
            print_success "Initial migration created: $MIGRATION_FILE"
        else
            print_status "Initial migration already exists: $MIGRATION_FILE"
        fi
        
        # Apply migrations to development branch
        print_status "Applying migrations to development branch..."
        supabase db push --project-ref $PROJECT_REF --branch development
        print_success "Database schema applied to development branch"
        
        # Setup Supabase GitHub Integration
        echo ""
        print_status "🔗 Setting up Supabase GitHub Integration"
        
        read -p "Do you want to enable Supabase GitHub integration for automatic branching? (y/n): " -n 1 -r
        echo ""
        if [[ $REPLY =~ ^[Yy]$ ]]; then
            setup_github_integration
        else
            print_warning "Skipping GitHub integration. You can set this up later."
            echo "Setup guide: https://supabase.com/docs/guides/deployment/branching/github-integration"
        fi
        echo ""
    else
        print_warning "Skipping Supabase setup. You can run 'supabase link --project-ref <ref>' later."
    fi
}

# Setup GitHub Integration with Supabase
setup_github_integration() {
    print_status "Setting up Supabase GitHub integration..."
    
    # Commit supabase directory to git if not already committed
    if [ -d "supabase" ]; then
        git add supabase/
        if ! git diff --staged --quiet; then
            git commit -m "feat: add supabase configuration for GitHub integration"
            print_success "Committed Supabase configuration to git"
        else
            print_status "Supabase configuration already in git"
        fi
    fi
    
    # Get GitHub repository information
    GITHUB_REPO=$(git config --get remote.origin.url | sed 's/.*github.com[:/]\([^.]*\).*/\1/')
    if [ -z "$GITHUB_REPO" ]; then
        print_error "Could not detect GitHub repository. Make sure origin is set to GitHub."
        return 1
    fi
    
    print_status "Detected GitHub repository: $GITHUB_REPO"
    
    # Enable GitHub integration
    print_status "Enabling GitHub integration on Supabase project..."
    echo "Manual steps required:"
    echo ""
    echo "1. Go to your Supabase Dashboard: https://supabase.com/dashboard/project/$PROJECT_REF"
    echo "2. Navigate to Settings > Integrations"
    echo "3. Click 'Enable GitHub Integration'"
    echo "4. Authorize Supabase to access your GitHub repository: $GITHUB_REPO"
    echo "5. Select which branches should trigger Supabase deployments:"
    echo "   • main → production branch"
    echo "   • develop → development branch"
    echo "   • feature/* → preview branches"
    echo ""
    echo "After enabling integration:"
    echo "• Push to main → Updates production database"
    echo "• Push to develop → Updates development database"
    echo "• Create PR → Creates preview branch automatically"
    echo ""
    
    read -p "Press Enter after completing the GitHub integration setup..."
    print_success "GitHub integration setup completed!"
}

# Setup Vercel Integration
setup_vercel_integration() {
    print_status "Setting up Vercel integration..."
    
    # Check if Vercel CLI is installed
    if ! command -v vercel &> /dev/null; then
        print_warning "Vercel CLI not installed. Installing globally..."
        npm install -g vercel
        print_success "Vercel CLI installed"
    fi
    
    echo ""
    print_status "🌐 Vercel Integration Setup"
    echo "We'll set up Vercel for full-stack deployment alongside Supabase."
    echo ""
    
    read -p "Do you want to set up Vercel integration now? (y/n): " -n 1 -r
    echo ""
    if [[ $REPLY =~ ^[Yy]$ ]]; then
        
        print_status "Running Vercel setup script..."
        if [ -f "scripts/vercel-management.sh" ]; then
            chmod +x scripts/vercel-management.sh
            ./scripts/vercel-management.sh setup
            
            echo ""
            print_status "Setting up environment variables for Vercel..."
            ./scripts/vercel-management.sh sync-env production $PROJECT_REF
            ./scripts/vercel-management.sh sync-env preview $PROJECT_REF
            
            print_success "Vercel integration setup completed!"
            
        else
            print_warning "Vercel management script not found. Manual setup required:"
            echo ""
            echo "Manual Vercel setup steps:"
            echo "1. Run: vercel"
            echo "2. Link your GitHub repository"
            echo "3. Set environment variables:"
            echo "   • NEXT_PUBLIC_SUPABASE_URL (environment-specific)"
            echo "   • NEXT_PUBLIC_SUPABASE_ANON_KEY"
            echo "4. Configure deployment settings in Vercel dashboard"
        fi
        
        echo ""
        print_status "GitHub Secrets to add for Vercel CI/CD:"
        echo "• VERCEL_TOKEN=<your-vercel-token>"
        echo "• VERCEL_ORG_ID=<from .vercel/project.json>"
        echo "• VERCEL_PROJECT_ID=<from .vercel/project.json>"
        echo ""
        print_status "Get your Vercel token at: https://vercel.com/account/tokens"
        
    else
        print_warning "Skipping Vercel integration. You can set this up later with:"
        echo "./scripts/vercel-management.sh setup"
    fi
    
    echo ""
}

# Deploy functions
deploy_functions() {
    print_status "Deploying Supabase Edge Functions..."
    
    if [ -d "supabase/functions" ]; then
        print_status "Deploying github-webhook function..."
        supabase functions deploy github-webhook
        
        print_status "Deploying github-setup function..."
        supabase functions deploy github-setup
        
        print_status "Deploying github-api function..."
        supabase functions deploy github-api
        
        print_success "All functions deployed"
    else
        print_warning "No functions directory found. You'll need to copy the function files first."
    fi
}

# Set secrets
set_secrets() {
    print_status "Setting up Supabase secrets..."
    
    print_warning "You'll need to set these secrets manually:"
    echo "supabase secrets set GH_APP_ID=<your-dev-app-id>"
    echo "supabase secrets set GH_PRIVATE_KEY=\"<your-dev-private-key>\""  
    echo "supabase secrets set GH_WEBHOOK_SECRET=<your-dev-webhook-secret>"
    echo ""
    echo "For GitHub Actions, add these secrets to your repository:"
    echo "• SUPABASE_PROJECT_REF=<your-project-ref>"
    echo "• SUPABASE_ACCESS_TOKEN=<your-supabase-access-token>"
    echo "• SLACK_WEBHOOK_URL=<optional-slack-webhook>"
    echo ""
    echo "Run these commands after you have your GitHub Apps configured."
}

# Final instructions
final_instructions() {
    print_success "Development environment setup complete!"
    echo ""
    print_status "Next steps:"
    echo "1. Edit .env.local with your actual values"
    echo "2. Create GitHub Apps (dev and prod) following the documentation"
    echo "3. Set Supabase secrets with the commands shown above"
    echo "4. Configure GitHub repository secrets for CI/CD"
    echo "5. Test the full-stack integration using feature branch workflow"
    echo "6. Start development with: npm run dev"
    echo ""
    print_status "Full-Stack Development Commands:"
    echo "• npm run dev                           # Start local development server"
    echo "• supabase functions deploy             # Deploy Edge Functions"
    echo "• supabase db push                     # Apply database changes"
    echo "• supabase branches create <name>       # Create database branch"
    echo "• ./scripts/vercel-management.sh setup  # Setup Vercel project"
    echo "• ./scripts/vercel-management.sh deploy # Deploy to Vercel"
    echo ""
    print_status "CI/CD Pipeline Overview:"
    echo "• Push to develop → Updates development database + Vercel preview"
    echo "• Push to main → Updates production database + Vercel production"
    echo "• Create PR → Creates isolated full-stack preview environment"
    echo "• Feature branch → Creates temporary full-stack environment"
    echo ""
    print_status "GitHub Repository Secrets Required:"
    echo "• SUPABASE_PROJECT_REF       # Your Supabase project reference"
    echo "• SUPABASE_ACCESS_TOKEN      # Supabase management API token" 
    echo "• SUPABASE_ANON_KEY         # Supabase anonymous/public key"
    echo "• VERCEL_TOKEN              # Vercel deployment token"
    echo "• VERCEL_ORG_ID             # From .vercel/project.json"
    echo "• VERCEL_PROJECT_ID         # From .vercel/project.json"
    echo ""
    print_status "Documentation:"
    echo "• Feature Development: CI-CD-QUICK-REFERENCE.md"
    echo "• Claude Guidelines: CLAUDE.md"
    echo "• Implementation Plan: docs/Implementation-Plan.md"
    echo "• Environment Setup: docs/development/environments.md"
    echo "• GitHub Integration: docs/github-integration/README.md"
}

# Main setup flow
main() {
    echo ""
    echo "================================================"
    echo "🔧 Synapse Development Environment Setup"
    echo "================================================"
    echo ""
    
    check_prerequisites
    setup_branches  
    setup_env_file
    install_dependencies
    
    read -p "Do you want to setup Supabase now? (y/n): " -n 1 -r
    echo ""
    if [[ $REPLY =~ ^[Yy]$ ]]; then
        setup_supabase
        deploy_functions
        set_secrets
        
        # Setup Vercel integration after Supabase
        setup_vercel_integration
    else
        print_warning "Skipping Supabase setup. Run this script again or follow manual setup."
    fi
    
    final_instructions
}

# Run main function
main "$@"