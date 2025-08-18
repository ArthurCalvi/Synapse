# Database Schema v2 (Normalized)

## Overview
This normalized schema addresses the issues identified in the initial design:
- Consistent UUID primary keys
- Proper foreign key relationships
- Eliminated redundant data
- Added missing constraints and indexes
- Separated concerns properly

## Core Tables

### users
```sql
CREATE TABLE users (
  id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
  github_username TEXT UNIQUE, -- Optional for email-only users
  email TEXT NOT NULL UNIQUE,
  name TEXT,
  avatar_url TEXT,
  color TEXT NOT NULL, -- Persistent highlight color (hex code)
  created_at TIMESTAMP DEFAULT NOW(),
  updated_at TIMESTAMP DEFAULT NOW()
);

-- Indexes
CREATE INDEX idx_users_github_username ON users(github_username) WHERE github_username IS NOT NULL;
CREATE INDEX idx_users_email ON users(email);
```

### github_installations
```sql
CREATE TABLE github_installations (
  id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
  installation_id BIGINT NOT NULL UNIQUE, -- GitHub's installation ID
  account_login TEXT NOT NULL,
  account_type TEXT NOT NULL CHECK (account_type IN ('User', 'Organization')),
  account_id BIGINT NOT NULL,
  suspended_at TIMESTAMP,
  created_at TIMESTAMP DEFAULT NOW(),
  updated_at TIMESTAMP DEFAULT NOW()
);

-- Indexes
CREATE UNIQUE INDEX idx_github_installations_id ON github_installations(installation_id);
CREATE INDEX idx_github_installations_account ON github_installations(account_login, account_type);
```

### github_repositories
```sql
CREATE TABLE github_repositories (
  id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
  installation_id UUID REFERENCES github_installations(id) ON DELETE CASCADE,
  repo_id BIGINT NOT NULL UNIQUE, -- GitHub's repository ID
  full_name TEXT NOT NULL, -- "owner/repo"
  name TEXT NOT NULL,
  private BOOLEAN NOT NULL DEFAULT FALSE,
  default_branch TEXT NOT NULL DEFAULT 'main',
  archived BOOLEAN NOT NULL DEFAULT FALSE,
  created_at TIMESTAMP DEFAULT NOW(),
  updated_at TIMESTAMP DEFAULT NOW(),
  
  -- Constraints
  CONSTRAINT valid_full_name CHECK (full_name ~ '^[^/]+/[^/]+$')
);

-- Indexes
CREATE UNIQUE INDEX idx_github_repositories_repo_id ON github_repositories(repo_id);
CREATE INDEX idx_github_repositories_installation ON github_repositories(installation_id);
CREATE INDEX idx_github_repositories_full_name ON github_repositories(full_name);
```

### projects
```sql
CREATE TABLE projects (
  id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
  github_repository_id UUID NOT NULL REFERENCES github_repositories(id) ON DELETE CASCADE,
  name TEXT NOT NULL, -- Display name (can differ from repo name)
  description TEXT,
  status_path TEXT NOT NULL DEFAULT 'status.md',
  prd_path TEXT NOT NULL DEFAULT 'docs/PRD.md',
  auxiliary_path TEXT NOT NULL DEFAULT 'auxiliary',
  active BOOLEAN NOT NULL DEFAULT TRUE,
  settings JSONB DEFAULT '{}',
  created_at TIMESTAMP DEFAULT NOW(),
  updated_at TIMESTAMP DEFAULT NOW(),
  
  -- Constraints
  UNIQUE(github_repository_id) -- One project per repository
);

-- Indexes
CREATE INDEX idx_projects_github_repository ON projects(github_repository_id);
CREATE INDEX idx_projects_active ON projects(active) WHERE active = TRUE;
```

### project_members
```sql
CREATE TABLE project_members (
  id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
  project_id UUID NOT NULL REFERENCES projects(id) ON DELETE CASCADE,
  user_id UUID NOT NULL REFERENCES users(id) ON DELETE CASCADE,
  role TEXT NOT NULL CHECK (role IN ('owner', 'editor', 'viewer')),
  permissions JSONB DEFAULT '{}',
  github_username TEXT, -- For verification
  invited_by UUID REFERENCES users(id),
  joined_at TIMESTAMP DEFAULT NOW(),
  last_verified TIMESTAMP,
  
  -- Constraints
  UNIQUE(project_id, user_id)
);

-- Indexes
CREATE INDEX idx_project_members_project ON project_members(project_id);
CREATE INDEX idx_project_members_user ON project_members(user_id);
CREATE INDEX idx_project_members_role ON project_members(role);
```

## Document Processing Tables

### ai_alignment_sessions
```sql
CREATE TABLE ai_alignment_sessions (
  id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
  project_id UUID NOT NULL REFERENCES projects(id) ON DELETE CASCADE,
  user_id UUID NOT NULL REFERENCES users(id) ON DELETE CASCADE,
  
  -- Input document
  document_url TEXT NOT NULL,
  document_type TEXT NOT NULL CHECK (document_type IN ('audio', 'pdf', 'markdown', 'text')),
  document_size_bytes INTEGER,
  
  -- Processing status
  status TEXT NOT NULL DEFAULT 'pending' 
    CHECK (status IN ('pending', 'processing', 'waiting_input', 'completed', 'failed')),
  
  -- AI Processing results (stored as references to files in Supabase Storage)
  transcription_file_path TEXT, -- AssemblyAI output
  analysis_file_path TEXT,      -- Gemini 2.5 Pro output
  questions_file_path TEXT,     -- GPT-5 output
  updates_file_path TEXT,       -- Claude Sonnet 4 output
  
  -- User responses
  user_responses JSONB,
  
  -- Metadata
  processing_started_at TIMESTAMP,
  processing_completed_at TIMESTAMP,
  error_details JSONB,
  
  created_at TIMESTAMP DEFAULT NOW(),
  updated_at TIMESTAMP DEFAULT NOW()
);

-- Indexes
CREATE INDEX idx_ai_sessions_project ON ai_alignment_sessions(project_id);
CREATE INDEX idx_ai_sessions_user ON ai_alignment_sessions(user_id);
CREATE INDEX idx_ai_sessions_status ON ai_alignment_sessions(status);
CREATE INDEX idx_ai_sessions_created ON ai_alignment_sessions(created_at DESC);
```

### document_updates
```sql
CREATE TABLE document_updates (
  id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
  session_id UUID NOT NULL REFERENCES ai_alignment_sessions(id) ON DELETE CASCADE,
  project_id UUID NOT NULL REFERENCES projects(id) ON DELETE CASCADE,
  
  -- Update details
  file_path TEXT NOT NULL, -- status.md, PRD.md, auxiliary/file.md
  change_type TEXT NOT NULL CHECK (change_type IN ('create', 'update', 'delete')),
  
  -- Content changes (stored as file references for large diffs)
  diff_file_path TEXT, -- Reference to diff file in storage
  preview_summary TEXT, -- Brief description of changes
  
  -- GitHub commit info (populated after successful write)
  github_commit_sha TEXT,
  github_commit_url TEXT,
  
  applied_at TIMESTAMP,
  created_at TIMESTAMP DEFAULT NOW()
);

-- Indexes
CREATE INDEX idx_document_updates_session ON document_updates(session_id);
CREATE INDEX idx_document_updates_project ON document_updates(project_id);
CREATE INDEX idx_document_updates_file ON document_updates(file_path);
CREATE INDEX idx_document_updates_applied ON document_updates(applied_at);
```

## Collaboration Tables

### highlights
```sql
CREATE TABLE highlights (
  id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
  project_id UUID NOT NULL REFERENCES projects(id) ON DELETE CASCADE,
  created_by UUID NOT NULL REFERENCES users(id) ON DELETE CASCADE,
  
  -- Location
  file_path TEXT NOT NULL,
  line_start INTEGER NOT NULL CHECK (line_start > 0),
  line_end INTEGER NOT NULL CHECK (line_end >= line_start),
  
  -- Content
  highlighted_text TEXT,
  context_before TEXT,
  context_after TEXT,
  
  -- Status
  active BOOLEAN NOT NULL DEFAULT TRUE,
  
  created_at TIMESTAMP DEFAULT NOW()
);

-- Indexes
CREATE INDEX idx_highlights_project ON highlights(project_id);
CREATE INDEX idx_highlights_file ON highlights(project_id, file_path);
CREATE INDEX idx_highlights_created_by ON highlights(created_by);
CREATE INDEX idx_highlights_active ON highlights(active) WHERE active = TRUE;
```

### highlight_acknowledgments
```sql
CREATE TABLE highlight_acknowledgments (
  id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
  highlight_id UUID NOT NULL REFERENCES highlights(id) ON DELETE CASCADE,
  user_id UUID NOT NULL REFERENCES users(id) ON DELETE CASCADE,
  acknowledged_at TIMESTAMP DEFAULT NOW(),
  
  -- Constraints
  UNIQUE(highlight_id, user_id)
);

-- Indexes
CREATE INDEX idx_highlight_acks_highlight ON highlight_acknowledgments(highlight_id);
CREATE INDEX idx_highlight_acks_user ON highlight_acknowledgments(user_id);
```

## System Tables

### update_locks
```sql
CREATE TABLE update_locks (
  id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
  project_id UUID NOT NULL REFERENCES projects(id) ON DELETE CASCADE,
  locked_by UUID NOT NULL REFERENCES users(id) ON DELETE CASCADE,
  session_id UUID REFERENCES ai_alignment_sessions(id) ON DELETE CASCADE,
  
  lock_type TEXT NOT NULL DEFAULT 'update' 
    CHECK (lock_type IN ('update', 'alignment', 'processing')),
  
  expires_at TIMESTAMP NOT NULL,
  created_at TIMESTAMP DEFAULT NOW(),
  
  -- Constraints
  UNIQUE(project_id) -- Only one lock per project
);

-- Indexes
CREATE INDEX idx_update_locks_project ON update_locks(project_id);
CREATE INDEX idx_update_locks_expires ON update_locks(expires_at);
CREATE INDEX idx_update_locks_user ON update_locks(locked_by);
```

### audit_log
```sql
CREATE TABLE audit_log (
  id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
  
  -- Context
  user_id UUID REFERENCES users(id) ON DELETE SET NULL,
  project_id UUID REFERENCES projects(id) ON DELETE CASCADE,
  session_id UUID REFERENCES ai_alignment_sessions(id) ON DELETE SET NULL,
  
  -- Event details
  action TEXT NOT NULL,
  resource_type TEXT NOT NULL,
  resource_id UUID,
  
  -- Data
  old_values JSONB,
  new_values JSONB,
  metadata JSONB,
  
  -- Request context
  ip_address INET,
  user_agent TEXT,
  
  created_at TIMESTAMP DEFAULT NOW()
);

-- Indexes
CREATE INDEX idx_audit_log_user ON audit_log(user_id);
CREATE INDEX idx_audit_log_project ON audit_log(project_id);
CREATE INDEX idx_audit_log_action ON audit_log(action);
CREATE INDEX idx_audit_log_created ON audit_log(created_at DESC);
```

## Views for Common Queries

### project_details_view
```sql
CREATE VIEW project_details AS
SELECT 
  p.id,
  p.name,
  p.description,
  p.status_path,
  p.prd_path,
  p.active,
  p.created_at,
  p.updated_at,
  
  -- GitHub repository details
  gr.full_name as repo_full_name,
  gr.private as repo_private,
  gr.default_branch,
  
  -- Installation details
  gi.account_login,
  gi.account_type,
  gi.installation_id as github_installation_id
  
FROM projects p
JOIN github_repositories gr ON p.github_repository_id = gr.id
JOIN github_installations gi ON gr.installation_id = gi.id
WHERE p.active = TRUE;
```

### user_projects_view
```sql
CREATE VIEW user_projects AS
SELECT 
  pm.user_id,
  pm.role,
  pm.joined_at,
  pd.*
  
FROM project_members pm
JOIN project_details pd ON pm.project_id = pd.id
WHERE pm.project_id IN (
  SELECT id FROM projects WHERE active = TRUE
);
```

## Data Migration from V1

### Migration Strategy
1. Create new tables alongside existing ones
2. Migrate data with proper normalization
3. Update application code to use new schema
4. Drop old tables after verification

### Key Migration Steps
```sql
-- 1. Migrate installations
INSERT INTO github_installations (installation_id, account_login, account_type, account_id, created_at)
SELECT DISTINCT installation_id, account_login, account_type, 0, created_at
FROM installations;

-- 2. Migrate repositories
INSERT INTO github_repositories (installation_id, repo_id, full_name, name, private, default_branch, created_at)
SELECT 
  gi.id, 
  ir.repo_id,
  ir.full_name,
  split_part(ir.full_name, '/', 2),
  ir.private,
  ir.default_branch,
  ir.updated_at
FROM installation_repositories ir
JOIN github_installations gi ON ir.installation_id = gi.installation_id;

-- 3. Migrate projects
INSERT INTO projects (github_repository_id, name, status_path, created_at)
SELECT 
  gr.id,
  split_part(gr.full_name, '/', 2),
  COALESCE(p.status_path, 'status.md'),
  p.created_at
FROM projects_old p
JOIN github_repositories gr ON p.repo_id = gr.repo_id;

-- Continue for other tables...
```

## Performance Considerations

### Partitioning Strategy
```sql
-- Partition audit_log by month
CREATE TABLE audit_log_2025_01 PARTITION OF audit_log
FOR VALUES FROM ('2025-01-01') TO ('2025-02-01');

-- Partition ai_alignment_sessions by project for large installations
-- (Implementation depends on usage patterns)
```

### Archival Strategy
- Archive completed `ai_alignment_sessions` older than 6 months
- Archive `audit_log` entries older than 1 year
- Compress stored files older than 3 months

## Schema Validation

### Consistency Checks
```sql
-- Ensure all projects have valid repositories
SELECT COUNT(*) FROM projects p
LEFT JOIN github_repositories gr ON p.github_repository_id = gr.id
WHERE gr.id IS NULL;

-- Ensure all project members have valid users
SELECT COUNT(*) FROM project_members pm
LEFT JOIN users u ON pm.user_id = u.id
WHERE u.id IS NULL;

-- Ensure highlight acknowledgments reference existing highlights
SELECT COUNT(*) FROM highlight_acknowledgments ha
LEFT JOIN highlights h ON ha.highlight_id = h.id
WHERE h.id IS NULL;
```

## Benefits of Normalized Schema

1. **Data Integrity**: Proper foreign keys prevent orphaned records
2. **Performance**: Strategic indexes improve query performance
3. **Consistency**: Eliminated redundant data storage
4. **Scalability**: Proper normalization supports future growth
5. **Maintainability**: Clear relationships and constraints
6. **Auditability**: Comprehensive audit trail
7. **Flexibility**: Junction tables support many-to-many relationships