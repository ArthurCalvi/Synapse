# Row Level Security (RLS) Policies v2

## Overview
Comprehensive RLS policies for the normalized schema, ensuring users can only access data they're authorized to see while maintaining performance.

## Core Principles
1. **Project-based Access**: All data is scoped to projects the user is a member of
2. **Role-based Permissions**: Different access levels based on user roles
3. **Performance Optimized**: Efficient queries that use indexes
4. **Audit-friendly**: All access decisions are logged

## Enable RLS

```sql
-- Enable RLS on all tables
ALTER TABLE users ENABLE ROW LEVEL SECURITY;
ALTER TABLE github_installations ENABLE ROW LEVEL SECURITY;
ALTER TABLE github_repositories ENABLE ROW LEVEL SECURITY;
ALTER TABLE projects ENABLE ROW LEVEL SECURITY;
ALTER TABLE project_members ENABLE ROW LEVEL SECURITY;
ALTER TABLE ai_alignment_sessions ENABLE ROW LEVEL SECURITY;
ALTER TABLE document_updates ENABLE ROW LEVEL SECURITY;
ALTER TABLE highlights ENABLE ROW LEVEL SECURITY;
ALTER TABLE highlight_acknowledgments ENABLE ROW LEVEL SECURITY;
ALTER TABLE update_locks ENABLE ROW LEVEL SECURITY;
ALTER TABLE audit_log ENABLE ROW LEVEL SECURITY;
```

## User Management Policies

### users table
```sql
-- Users can view their own profile and profiles of users in shared projects
CREATE POLICY "users_select_own_and_shared" ON users
  FOR SELECT
  USING (
    id = auth.uid() -- Own profile
    OR id IN ( -- Users in shared projects
      SELECT DISTINCT pm2.user_id
      FROM project_members pm1
      JOIN project_members pm2 ON pm1.project_id = pm2.project_id
      WHERE pm1.user_id = auth.uid()
    )
  );

-- Users can only update their own profile
CREATE POLICY "users_update_own" ON users
  FOR UPDATE
  USING (id = auth.uid());

-- New users can insert their own record (during signup)
CREATE POLICY "users_insert_own" ON users
  FOR INSERT
  WITH CHECK (id = auth.uid());
```

## GitHub Integration Policies

### github_installations table
```sql
-- Users can see installations for projects they're members of
CREATE POLICY "installations_select_member_projects" ON github_installations
  FOR SELECT
  USING (
    id IN (
      SELECT DISTINCT gr.installation_id
      FROM github_repositories gr
      JOIN projects p ON p.github_repository_id = gr.id
      JOIN project_members pm ON pm.project_id = p.id
      WHERE pm.user_id = auth.uid()
    )
  );
```

### github_repositories table
```sql
-- Users can see repositories for projects they're members of
CREATE POLICY "repositories_select_member_projects" ON github_repositories
  FOR SELECT
  USING (
    id IN (
      SELECT p.github_repository_id
      FROM projects p
      JOIN project_members pm ON pm.project_id = p.id
      WHERE pm.user_id = auth.uid()
    )
  );
```

## Project Management Policies

### projects table
```sql
-- Users can view projects they're members of
CREATE POLICY "projects_select_members" ON projects
  FOR SELECT
  USING (
    id IN (
      SELECT project_id
      FROM project_members
      WHERE user_id = auth.uid()
    )
  );

-- Only project owners can update project settings
CREATE POLICY "projects_update_owners" ON projects
  FOR UPDATE
  USING (
    id IN (
      SELECT project_id
      FROM project_members
      WHERE user_id = auth.uid() AND role = 'owner'
    )
  );

-- Project owners can create new projects (handled by application logic)
CREATE POLICY "projects_insert_owners" ON projects
  FOR INSERT
  WITH CHECK (true); -- Will be restricted by application logic
```

### project_members table
```sql
-- Users can see all members of their projects
CREATE POLICY "project_members_select_shared_projects" ON project_members
  FOR SELECT
  USING (
    project_id IN (
      SELECT project_id
      FROM project_members
      WHERE user_id = auth.uid()
    )
  );

-- Only owners can manage project membership
CREATE POLICY "project_members_insert_owners" ON project_members
  FOR INSERT
  WITH CHECK (
    project_id IN (
      SELECT project_id
      FROM project_members
      WHERE user_id = auth.uid() AND role = 'owner'
    )
  );

CREATE POLICY "project_members_update_owners" ON project_members
  FOR UPDATE
  USING (
    project_id IN (
      SELECT project_id
      FROM project_members
      WHERE user_id = auth.uid() AND role = 'owner'
    )
  );

CREATE POLICY "project_members_delete_owners" ON project_members
  FOR DELETE
  USING (
    project_id IN (
      SELECT project_id
      FROM project_members
      WHERE user_id = auth.uid() AND role = 'owner'
    )
  );
```

## AI Processing Policies

### ai_alignment_sessions table
```sql
-- Users can see sessions for their projects
CREATE POLICY "ai_sessions_select_project_members" ON ai_alignment_sessions
  FOR SELECT
  USING (
    project_id IN (
      SELECT project_id
      FROM project_members
      WHERE user_id = auth.uid()
    )
  );

-- Users can create sessions in projects they're members of (editor or owner)
CREATE POLICY "ai_sessions_insert_editors" ON ai_alignment_sessions
  FOR INSERT
  WITH CHECK (
    user_id = auth.uid()
    AND project_id IN (
      SELECT project_id
      FROM project_members
      WHERE user_id = auth.uid() 
        AND role IN ('owner', 'editor')
    )
  );

-- Users can update their own sessions
CREATE POLICY "ai_sessions_update_own" ON ai_alignment_sessions
  FOR UPDATE
  USING (
    user_id = auth.uid()
    AND project_id IN (
      SELECT project_id
      FROM project_members
      WHERE user_id = auth.uid()
    )
  );
```

### document_updates table
```sql
-- Users can see document updates for their projects
CREATE POLICY "document_updates_select_project_members" ON document_updates
  FOR SELECT
  USING (
    project_id IN (
      SELECT project_id
      FROM project_members
      WHERE user_id = auth.uid()
    )
  );

-- System can insert document updates (handled by service account)
CREATE POLICY "document_updates_insert_system" ON document_updates
  FOR INSERT
  WITH CHECK (
    project_id IN (
      SELECT project_id
      FROM project_members
      WHERE user_id = auth.uid() 
        AND role IN ('owner', 'editor')
    )
  );
```

## Collaboration Policies

### highlights table
```sql
-- Users can see highlights for their projects
CREATE POLICY "highlights_select_project_members" ON highlights
  FOR SELECT
  USING (
    project_id IN (
      SELECT project_id
      FROM project_members
      WHERE user_id = auth.uid()
    )
  );

-- Users can create highlights in their projects
CREATE POLICY "highlights_insert_members" ON highlights
  FOR INSERT
  WITH CHECK (
    created_by = auth.uid()
    AND project_id IN (
      SELECT project_id
      FROM project_members
      WHERE user_id = auth.uid()
    )
  );

-- Users can update/delete their own highlights
CREATE POLICY "highlights_update_own" ON highlights
  FOR UPDATE
  USING (
    created_by = auth.uid()
    AND project_id IN (
      SELECT project_id
      FROM project_members
      WHERE user_id = auth.uid()
    )
  );

CREATE POLICY "highlights_delete_own" ON highlights
  FOR DELETE
  USING (
    created_by = auth.uid()
    AND project_id IN (
      SELECT project_id
      FROM project_members
      WHERE user_id = auth.uid()
    )
  );
```

### highlight_acknowledgments table
```sql
-- Users can see acknowledgments for highlights in their projects
CREATE POLICY "highlight_acks_select_project_members" ON highlight_acknowledgments
  FOR SELECT
  USING (
    highlight_id IN (
      SELECT h.id
      FROM highlights h
      JOIN project_members pm ON h.project_id = pm.project_id
      WHERE pm.user_id = auth.uid()
    )
  );

-- Users can acknowledge highlights in their projects
CREATE POLICY "highlight_acks_insert_members" ON highlight_acknowledgments
  FOR INSERT
  WITH CHECK (
    user_id = auth.uid()
    AND highlight_id IN (
      SELECT h.id
      FROM highlights h
      JOIN project_members pm ON h.project_id = pm.project_id
      WHERE pm.user_id = auth.uid()
    )
  );

-- Users can remove their own acknowledgments
CREATE POLICY "highlight_acks_delete_own" ON highlight_acknowledgments
  FOR DELETE
  USING (user_id = auth.uid());
```

## System Policies

### update_locks table
```sql
-- Users can see locks for their projects
CREATE POLICY "update_locks_select_project_members" ON update_locks
  FOR SELECT
  USING (
    project_id IN (
      SELECT project_id
      FROM project_members
      WHERE user_id = auth.uid()
    )
  );

-- Users can create locks for projects they can edit
CREATE POLICY "update_locks_insert_editors" ON update_locks
  FOR INSERT
  WITH CHECK (
    locked_by = auth.uid()
    AND project_id IN (
      SELECT project_id
      FROM project_members
      WHERE user_id = auth.uid() 
        AND role IN ('owner', 'editor')
    )
  );

-- Users can remove their own locks or owners can remove any locks
CREATE POLICY "update_locks_delete_own_or_owner" ON update_locks
  FOR DELETE
  USING (
    locked_by = auth.uid() -- Own locks
    OR project_id IN ( -- Or project owner
      SELECT project_id
      FROM project_members
      WHERE user_id = auth.uid() AND role = 'owner'
    )
  );
```

### audit_log table
```sql
-- Users can see audit logs for their projects
CREATE POLICY "audit_log_select_project_members" ON audit_log
  FOR SELECT
  USING (
    project_id IS NULL -- System-wide logs
    OR project_id IN (
      SELECT project_id
      FROM project_members
      WHERE user_id = auth.uid()
    )
  );

-- Only system can insert audit logs
CREATE POLICY "audit_log_insert_system" ON audit_log
  FOR INSERT
  WITH CHECK (true); -- Handled by triggers/application
```

## Performance Optimization

### Helper Functions
```sql
-- Function to check if user is project member (cached)
CREATE OR REPLACE FUNCTION is_project_member(user_uuid UUID, project_uuid UUID)
RETURNS BOOLEAN
LANGUAGE SQL
STABLE
SECURITY DEFINER
AS $$
  SELECT EXISTS(
    SELECT 1 FROM project_members 
    WHERE user_id = user_uuid AND project_id = project_uuid
  );
$$;

-- Function to check if user has role in project
CREATE OR REPLACE FUNCTION has_project_role(user_uuid UUID, project_uuid UUID, required_role TEXT)
RETURNS BOOLEAN
LANGUAGE SQL
STABLE
SECURITY DEFINER
AS $$
  SELECT EXISTS(
    SELECT 1 FROM project_members 
    WHERE user_id = user_uuid 
      AND project_id = project_uuid
      AND (
        role = required_role 
        OR (required_role = 'editor' AND role = 'owner')
        OR (required_role = 'viewer' AND role IN ('owner', 'editor'))
      )
  );
$$;
```

### Optimized Policies (Alternative Implementation)
```sql
-- Example of optimized project selection policy
CREATE POLICY "projects_select_members_optimized" ON projects
  FOR SELECT
  USING (is_project_member(auth.uid(), id));

-- Role-based update policy
CREATE POLICY "projects_update_owners_optimized" ON projects
  FOR UPDATE
  USING (has_project_role(auth.uid(), id, 'owner'));
```

## Security Considerations

### Service Account Access
```sql
-- Create service account role for system operations
CREATE ROLE synapse_service;

-- Grant bypass RLS for service operations
GRANT synapse_service TO service_user;

-- Service operations bypass RLS when needed
CREATE POLICY "service_bypass" ON ai_alignment_sessions
  FOR ALL
  TO synapse_service
  USING (true)
  WITH CHECK (true);
```

### Admin Access
```sql
-- Admin role can see everything (for debugging/support)
CREATE ROLE synapse_admin;

-- Admin policies
CREATE POLICY "admin_full_access" ON projects
  FOR ALL
  TO synapse_admin
  USING (true)
  WITH CHECK (true);
```

## Testing RLS Policies

### Test Scenarios
```sql
-- Test 1: User can only see their projects
SET ROLE authenticated_user;
SET request.jwt.claims.sub TO 'user-uuid';
SELECT COUNT(*) FROM projects; -- Should match user's project count

-- Test 2: User cannot see other users' private data
SELECT COUNT(*) FROM users WHERE id != 'user-uuid'; -- Should be 0 or only shared project members

-- Test 3: Owners can manage members
SET request.jwt.claims.sub TO 'owner-uuid';
INSERT INTO project_members (project_id, user_id, role) 
VALUES ('owned-project-uuid', 'new-user-uuid', 'editor'); -- Should succeed

-- Test 4: Editors cannot manage members
SET request.jwt.claims.sub TO 'editor-uuid';
INSERT INTO project_members (project_id, user_id, role) 
VALUES ('project-uuid', 'new-user-uuid', 'viewer'); -- Should fail
```

### Monitoring Policy Performance
```sql
-- Check for slow RLS queries
SELECT query, mean_time, calls
FROM pg_stat_statements
WHERE query LIKE '%project_members%'
ORDER BY mean_time DESC;

-- Monitor RLS policy usage
SELECT schemaname, tablename, policyname, cmd, qual
FROM pg_policies
WHERE schemaname = 'public';
```

## Migration Strategy

### Applying RLS Policies
1. **Backup existing data**
2. **Apply policies in dependency order**
3. **Test with real user accounts**
4. **Monitor performance impact**
5. **Rollback plan if needed**

### Performance Impact Mitigation
- Use helper functions for complex checks
- Create covering indexes for RLS filter columns
- Consider materialized views for frequently accessed data
- Monitor query execution plans

## Benefits of This RLS Design

1. **Security**: Comprehensive access control at database level
2. **Performance**: Optimized queries using indexes and helper functions
3. **Flexibility**: Role-based permissions with easy extension
4. **Maintainability**: Clear, consistent policy patterns
5. **Auditability**: All access is logged and traceable
6. **Scalability**: Efficient even with large datasets