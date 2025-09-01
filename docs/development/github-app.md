# GitHub App Setup Guide

## Overview

Step-by-step instructions to implement and test the GitHub integration for Synapse.

## Prerequisites

1. Supabase project created (EU region preferred)
2. GitHub account with ability to create Apps
3. Node.js environment for local testing

## Step 1: Database Setup

Run this SQL in your Supabase SQL editor:

```sql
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
```

## Step 2: Create Supabase Edge Functions

### 2.1 Webhook Handler

```bash
supabase functions new github-webhook
```

Copy the webhook handler code from `/examples/github-integration/webhook-handler.ts`

### 2.2 Setup Callback

```bash
supabase functions new github-setup
```

Copy the setup handler code from `/examples/github-integration/setup-handler.ts`

### 2.3 API Handler

```bash
supabase functions new github-api
```

Copy the API handler code from `/examples/github-integration/api-handler.ts`

## Step 3: Deploy Functions

```bash
# Set secrets
supabase secrets set GH_APP_ID=<your-app-id>
supabase secrets set GH_PRIVATE_KEY="<your-private-key>"
supabase secrets set GH_WEBHOOK_SECRET=<your-webhook-secret>

# Deploy functions
supabase functions deploy github-webhook
supabase functions deploy github-setup
supabase functions deploy github-api
```

## Step 4: Create GitHub App

1. Go to [GitHub App Settings](https://github.com/settings/apps/new)
2. Configure:
   - **Name**: Synapse Dev (or your choice)
   - **Homepage URL**: Your domain or localhost
   - **Webhook URL**: `https://<project>.supabase.co/functions/v1/github-webhook`
   - **Webhook secret**: Generate a random string
   - **Setup URL**: `https://<project>.supabase.co/functions/v1/github-setup`
   
3. Set Permissions:
   - **Repository permissions**:
     - Contents: Read & Write
     - Issues: Read & Write
     - Pull requests: Read
     - Metadata: Read
   
4. Subscribe to events:
   - installation
   - installation_repositories
   - push
   - issues
   - pull_request

5. After creation:
   - Note the App ID
   - Generate and download private key
   - Note the client ID and generate client secret

## Step 5: Test with HTML Interface

Use the `test-interface.html` file to:
1. Install the GitHub App
2. List repositories
3. Read and write files
4. View webhook events

## Step 6: Verify Installation

### Check webhook events:
```sql
SELECT event_type, delivery_id, created_at 
FROM github_events 
ORDER BY created_at DESC;
```

### Check installations:
```sql
SELECT * FROM github_installations;
```

### Check repositories:
```sql
SELECT * FROM github_repositories;
```

## Troubleshooting

### Webhook not receiving events
- Check webhook URL is correct
- Verify webhook secret matches
- Look at GitHub App advanced tab for delivery attempts

### Authentication errors
- Ensure private key is properly formatted (newlines)
- Check App ID is correct
- Verify installation ID is valid

### Permission errors
- Confirm App has correct repository permissions
- Check if repository is within installation scope
- Verify user has access to the repository

## Next Steps

Once GitHub integration is working:
1. Add Redis caching for installation tokens
2. Implement AI pipeline
3. Build production UI with Next.js