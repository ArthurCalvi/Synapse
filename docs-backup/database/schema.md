# Database Schema

## Overview

PostgreSQL database hosted on Supabase with Row-Level Security (RLS) for data isolation.

## Core Tables

### users
- Stores user information from GitHub/Email auth
- Links to Supabase Auth

### github_installations
- GitHub App installation records
- Links account to installation ID

### github_repositories  
- Repositories accessible via installation
- Cached from GitHub API

### projects
- Synapse projects linked to GitHub repos
- Stores paths for status.md and PRD.md

### ai_alignment_sessions
- Document processing sessions
- Tracks AI pipeline status
- Stores file references to outputs

### highlights
- Visual change tracking
- Color-coded by user
- Acknowledgment system

## Relationships

```
users ←→ project_members ←→ projects
                              ↓
                    github_repositories
                              ↓
                    github_installations
                    
projects ←→ ai_alignment_sessions
    ↓              ↓
highlights    document_updates
```

## Security

- RLS policies enforce access control
- Users only see their projects
- Audit trail for all changes

## Implementation SQL

See `/docs/github-integration/README.md` for setup SQL.