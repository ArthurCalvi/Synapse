# Unified Authorization Service

## Overview
A unified authorization layer that bridges Supabase Auth (user identity) with GitHub App permissions (repository access), providing a single source of truth for access control.

## Architecture

### Components
1. **Supabase Auth**: Primary identity provider (GitHub OAuth or Email Magic Link)
2. **GitHub App**: Repository access provider
3. **Authorization Service**: Bridges the two systems

### Authorization Flow
```mermaid
graph TD
    A[User Request] --> B{Authenticated?}
    B -->|No| C[Redirect to Supabase Auth]
    B -->|Yes| D[Check Project Access]
    D --> E{User in project_members?}
    E -->|No| F[Access Denied]
    E -->|Yes| G[Get GitHub Installation]
    G --> H{Installation Active?}
    H -->|No| I[Prompt Install GitHub App]
    H -->|Yes| J[Generate Installation Token]
    J --> K[Perform GitHub Operation]
```

## Database Schema Extensions

### Enhanced project_members table
```sql
CREATE TABLE project_members (
  id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
  project_id UUID REFERENCES projects(id) ON DELETE CASCADE,
  user_id UUID REFERENCES users(id) ON DELETE CASCADE,
  role TEXT CHECK (role IN ('owner', 'editor', 'viewer')),
  github_username TEXT, -- Optional: for verification
  permissions JSONB DEFAULT '{}', -- Granular permissions
  invited_by UUID REFERENCES users(id),
  joined_at TIMESTAMP DEFAULT NOW(),
  last_verified TIMESTAMP, -- Last GitHub access check
  UNIQUE(project_id, user_id)
);
```

### Authorization cache table
```sql
CREATE TABLE auth_cache (
  id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
  user_id UUID REFERENCES users(id) ON DELETE CASCADE,
  project_id UUID REFERENCES projects(id) ON DELETE CASCADE,
  github_permissions JSONB, -- Cached GitHub permissions
  expires_at TIMESTAMP,
  created_at TIMESTAMP DEFAULT NOW(),
  UNIQUE(user_id, project_id)
);
```

## Authorization Service API

### Check Access
```typescript
interface AuthorizationService {
  async checkAccess(userId: string, projectId: string, action: string): Promise<boolean> {
    // 1. Check Supabase RLS
    const member = await supabase
      .from('project_members')
      .select('role, permissions')
      .eq('user_id', userId)
      .eq('project_id', projectId)
      .single();
    
    if (!member) return false;
    
    // 2. Check role-based permissions
    if (!hasPermission(member.role, action)) return false;
    
    // 3. For write operations, verify GitHub access
    if (isWriteAction(action)) {
      const hasGitHubAccess = await verifyGitHubAccess(userId, projectId);
      if (!hasGitHubAccess) return false;
    }
    
    return true;
  }
  
  async verifyGitHubAccess(userId: string, projectId: string): Promise<boolean> {
    // Check cache first
    const cached = await getCachedAuth(userId, projectId);
    if (cached && !isExpired(cached)) return true;
    
    // Verify with GitHub
    const project = await getProject(projectId);
    const installation = await getInstallation(project.installation_id);
    
    if (!installation) return false;
    
    // Cache the result
    await cacheAuth(userId, projectId, installation);
    return true;
  }
}
```

## Permission Model

### Role-Based Access Control (RBAC)
```typescript
const PERMISSIONS = {
  owner: ['read', 'write', 'delete', 'manage_members', 'manage_settings'],
  editor: ['read', 'write'],
  viewer: ['read']
};

const ACTIONS = {
  VIEW_STATUS: 'read',
  UPDATE_STATUS: 'write',
  UPDATE_PRD: 'write',
  MANAGE_PROJECT: 'manage_settings',
  INVITE_MEMBERS: 'manage_members'
};
```

### Granular Permissions (Future)
```json
{
  "permissions": {
    "status": ["read", "write"],
    "prd": ["read"],
    "auxiliary": ["read", "write"],
    "tasks": ["read", "write", "assign"],
    "settings": []
  }
}
```

## RLS Policies Integration

### Base RLS Policy Template
```sql
-- Users can only see projects they're members of
CREATE POLICY "users_view_own_projects" ON projects
  FOR SELECT USING (
    id IN (
      SELECT project_id FROM project_members 
      WHERE user_id = auth.uid()
    )
  );

-- Users can only update projects where they have write permission
CREATE POLICY "users_update_with_permission" ON projects
  FOR UPDATE USING (
    id IN (
      SELECT project_id FROM project_members 
      WHERE user_id = auth.uid() 
      AND role IN ('owner', 'editor')
    )
  );
```

## Security Considerations

### Access Verification Strategy
1. **Initial Load**: Verify user is in project_members
2. **Read Operations**: RLS handles authorization
3. **Write Operations**: Additional GitHub verification
4. **Caching**: 5-minute cache for GitHub permissions
5. **Audit**: Log all authorization decisions

### Edge Cases
- User removed from GitHub but still in project_members
  - Solution: Periodic sync job (every hour)
  - Immediate check on write operations
- GitHub App uninstalled but project exists
  - Solution: Webhook handler marks projects as inactive
  - Prompt user to reinstall
- Email-only users (no GitHub account)
  - Solution: Read-only access unless explicitly granted write
  - Cannot perform GitHub operations directly

## Implementation Phases

### Phase 1: Basic Integration (MVP)
- Simple project_members check
- No GitHub verification
- Basic owner/member roles

### Phase 2: GitHub Verification
- Add GitHub access verification for writes
- Implement permission caching
- Add sync webhooks

### Phase 3: Granular Permissions
- Implement granular permission system
- Add permission UI
- Support custom roles

## API Endpoints

### Authorization Check
```typescript
// GET /api/auth/check
{
  userId: string,
  projectId: string,
  action: string
}
// Response
{
  authorized: boolean,
  reason?: string
}
```

### Refresh Permissions
```typescript
// POST /api/auth/refresh
{
  userId: string,
  projectId: string
}
// Response
{
  permissions: Permission[],
  expiresAt: Date
}
```

## Monitoring & Logging

### Metrics to Track
- Authorization check latency
- Cache hit rate
- GitHub API calls
- Failed authorization attempts
- Permission sync frequency

### Audit Log
```sql
CREATE TABLE auth_audit_log (
  id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
  user_id UUID REFERENCES users(id),
  project_id UUID REFERENCES projects(id),
  action TEXT,
  authorized BOOLEAN,
  reason TEXT,
  metadata JSONB,
  created_at TIMESTAMP DEFAULT NOW()
);
```

## Error Handling

### User-Facing Messages
- "You don't have permission to update this project"
- "GitHub App needs to be reinstalled for this repository"
- "Your access needs to be verified. Please try again."

### Recovery Actions
- Prompt to request access from project owner
- Link to GitHub App installation page
- Automatic retry with fresh permissions

## Future Enhancements

1. **OAuth Scopes**: Request minimal GitHub OAuth scopes
2. **Fine-grained PATs**: Support GitHub's fine-grained personal access tokens
3. **Team Sync**: Sync GitHub team memberships
4. **SSO Integration**: Support enterprise SSO providers
5. **Delegation**: Allow temporary permission delegation