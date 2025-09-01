#!/bin/bash

# Vercel Environment Management Script
# Provides utilities for managing Vercel deployments and environment variables

set -e

# Colors for output
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
PURPLE='\033[0;35m'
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

print_header() {
    echo -e "${PURPLE}[VERCEL]${NC} $1"
}

# Check prerequisites
check_prerequisites() {
    print_status "Checking Vercel CLI prerequisites..."
    
    if ! command -v vercel &> /dev/null; then
        print_error "Vercel CLI is not installed. Install with: npm i -g vercel"
        exit 1
    fi
    
    if ! command -v node &> /dev/null; then
        print_error "Node.js is not installed. Please install Node.js 18+ and try again."
        exit 1
    fi
    
    print_success "Prerequisites check completed"
}

# Setup Vercel project
setup_vercel_project() {
    print_header "Setting up Vercel project..."
    
    # Check if already linked
    if [ -f ".vercel/project.json" ]; then
        print_status "Vercel project already linked"
        VERCEL_PROJECT_ID=$(cat .vercel/project.json | grep -o '"projectId":"[^"]*' | cut -d'"' -f4)
        VERCEL_ORG_ID=$(cat .vercel/project.json | grep -o '"orgId":"[^"]*' | cut -d'"' -f4)
        echo "Project ID: $VERCEL_PROJECT_ID"
        echo "Org ID: $VERCEL_ORG_ID"
    else
        print_status "Linking Vercel project..."
        echo "This will create a new Vercel project or link to existing one."
        vercel link
        
        # Extract IDs
        VERCEL_PROJECT_ID=$(cat .vercel/project.json | grep -o '"projectId":"[^"]*' | cut -d'"' -f4)
        VERCEL_ORG_ID=$(cat .vercel/project.json | grep -o '"orgId":"[^"]*' | cut -d'"' -f4)
        
        print_success "Vercel project linked successfully"
        print_warning "Add these to your GitHub Secrets:"
        echo "VERCEL_PROJECT_ID=$VERCEL_PROJECT_ID"
        echo "VERCEL_ORG_ID=$VERCEL_ORG_ID"
    fi
}

# Sync environment variables
sync_environment_variables() {
    print_header "Syncing environment variables..."
    
    local ENVIRONMENT=${1:-"preview"}
    local SUPABASE_PROJECT_REF=${2:-""}
    
    if [ -z "$SUPABASE_PROJECT_REF" ]; then
        read -p "Enter your Supabase Project Reference ID: " SUPABASE_PROJECT_REF
    fi
    
    print_status "Setting up environment variables for: $ENVIRONMENT"
    
    # Set environment-specific Supabase URL
    case $ENVIRONMENT in
        "production")
            SUPABASE_URL="https://$SUPABASE_PROJECT_REF.supabase.co"
            ;;
        "preview")
            SUPABASE_URL="https://development-$SUPABASE_PROJECT_REF.supabase.co"
            ;;
        "development")
            SUPABASE_URL="https://development-$SUPABASE_PROJECT_REF.supabase.co"
            ;;
        *)
            print_error "Unknown environment: $ENVIRONMENT"
            print_status "Valid environments: production, preview, development"
            exit 1
            ;;
    esac
    
    print_status "Setting NEXT_PUBLIC_SUPABASE_URL=$SUPABASE_URL"
    vercel env add NEXT_PUBLIC_SUPABASE_URL "$SUPABASE_URL" $ENVIRONMENT --yes || print_warning "Variable may already exist"
    
    # Prompt for anon key if not provided
    if [ -z "$SUPABASE_ANON_KEY" ]; then
        read -p "Enter your Supabase Anon Key: " SUPABASE_ANON_KEY
    fi
    
    print_status "Setting NEXT_PUBLIC_SUPABASE_ANON_KEY"
    vercel env add NEXT_PUBLIC_SUPABASE_ANON_KEY "$SUPABASE_ANON_KEY" $ENVIRONMENT --yes || print_warning "Variable may already exist"
    
    print_success "Environment variables synced for $ENVIRONMENT"
}

# List all environments
list_environments() {
    print_header "Vercel Project Information"
    
    print_status "Project details:"
    vercel project ls
    
    print_status "Environment variables:"
    vercel env ls
    
    print_status "Recent deployments:"
    vercel ls --limit 10
}

# Deploy to specific environment
deploy_environment() {
    print_header "Deploying to Vercel..."
    
    local ENVIRONMENT=${1:-"preview"}
    
    print_status "Building application..."
    npm run build
    
    case $ENVIRONMENT in
        "production")
            print_status "Deploying to production..."
            vercel --prod
            ;;
        "preview"|"development")
            print_status "Deploying to preview..."
            vercel
            ;;
        *)
            print_error "Unknown environment: $ENVIRONMENT"
            print_status "Valid environments: production, preview"
            exit 1
            ;;
    esac
    
    print_success "Deployment completed"
}

# Clean up old deployments
cleanup_deployments() {
    print_header "Cleaning up old deployments..."
    
    print_status "Listing recent deployments..."
    vercel ls --limit 20
    
    print_warning "Manual cleanup required - Vercel doesn't provide automatic cleanup"
    print_status "You can remove old deployments from the Vercel dashboard"
    print_status "Or use: vercel rm <deployment-url>"
}

# Setup GitHub integration
setup_github_integration() {
    print_header "Setting up GitHub integration..."
    
    print_status "Vercel GitHub integration setup:"
    echo "1. Go to your Vercel dashboard: https://vercel.com/dashboard"
    echo "2. Select your project"
    echo "3. Go to Settings → Git"
    echo "4. Connect your GitHub repository"
    echo "5. Configure deployment branches:"
    echo "   • Production Branch: main"
    echo "   • Enable automatic deployments for:"
    echo "     - main (Production)"
    echo "     - develop (Preview)" 
    echo "6. Set up deployment protection for production"
    echo ""
    print_status "GitHub Secrets to add:"
    echo "VERCEL_TOKEN=<your-vercel-token>"
    echo "VERCEL_ORG_ID=<from .vercel/project.json>"
    echo "VERCEL_PROJECT_ID=<from .vercel/project.json>"
}

# Create vercel.json configuration
create_vercel_config() {
    print_header "Creating Vercel configuration..."
    
    if [ -f "vercel.json" ]; then
        print_warning "vercel.json already exists"
        read -p "Overwrite existing configuration? (y/n): " -n 1 -r
        echo ""
        if [[ ! $REPLY =~ ^[Yy]$ ]]; then
            return
        fi
    fi
    
    cat > vercel.json << 'EOF'
{
  "buildCommand": "npm run build",
  "outputDirectory": "out",
  "framework": "nextjs",
  "installCommand": "npm ci",
  "regions": ["iad1"],
  "functions": {
    "pages/api/**/*.js": {
      "maxDuration": 30
    }
  },
  "headers": [
    {
      "source": "/api/(.*)",
      "headers": [
        { "key": "Access-Control-Allow-Origin", "value": "*" },
        { "key": "Access-Control-Allow-Methods", "value": "GET, POST, PUT, DELETE, OPTIONS" },
        { "key": "Access-Control-Allow-Headers", "value": "Content-Type, Authorization" }
      ]
    }
  ],
  "rewrites": [
    {
      "source": "/api/(.*)",
      "destination": "/api/$1"
    }
  ]
}
EOF
    
    print_success "vercel.json created with optimized configuration"
    print_status "Configuration includes:"
    echo "• Next.js framework detection"
    echo "• Optimized for US East region (iad1)"
    echo "• API route CORS headers"
    echo "• 30-second function timeout"
}

# Show help
show_help() {
    echo ""
    echo "🚀 Vercel Environment Management Script"
    echo ""
    echo "Usage: $0 [command] [options]"
    echo ""
    echo "Commands:"
    echo "  setup              - Setup Vercel project and link repository"
    echo "  sync-env [env]     - Sync environment variables (production, preview, development)"
    echo "  list               - List environments, deployments, and variables"
    echo "  deploy [env]       - Deploy to environment (production, preview)"
    echo "  cleanup            - Clean up old deployments"
    echo "  github-setup      - Show GitHub integration setup instructions"
    echo "  create-config      - Create optimized vercel.json configuration"
    echo "  help               - Show this help message"
    echo ""
    echo "Examples:"
    echo "  $0 setup"
    echo "  $0 sync-env production"
    echo "  $0 deploy preview"
    echo ""
    echo "Environment Variables:"
    echo "  SUPABASE_PROJECT_REF  - Supabase project reference ID"
    echo "  SUPABASE_ANON_KEY     - Supabase anonymous key"
    echo "  VERCEL_TOKEN          - Vercel authentication token"
    echo ""
}

# Main script logic
main() {
    case ${1:-help} in
        setup)
            check_prerequisites
            setup_vercel_project
            print_status "Next steps:"
            echo "1. Run: $0 sync-env production"
            echo "2. Run: $0 sync-env preview" 
            echo "3. Run: $0 github-setup"
            ;;
        sync-env)
            check_prerequisites
            sync_environment_variables ${2:-preview}
            ;;
        list)
            check_prerequisites
            list_environments
            ;;
        deploy)
            check_prerequisites
            deploy_environment ${2:-preview}
            ;;
        cleanup)
            check_prerequisites
            cleanup_deployments
            ;;
        github-setup)
            setup_github_integration
            ;;
        create-config)
            create_vercel_config
            ;;
        help|--help|-h)
            show_help
            ;;
        *)
            print_error "Unknown command: $1"
            show_help
            exit 1
            ;;
    esac
}

# Run main function
main "$@"