## GitHub Integration

### Goals (MVP)
- Show only repositories where the Synapse GitHub App is installed (personal/org).
- Let users pick a repo to become a `project` in Synapse.
- Read and write `status.md`, `PRD.md` and auxiliary markdown files via App installation tokens.
- Write directly to the default branch (no PRs) for MVP; merges handled outside Synapse.

### App Permissions (MVP)
- Repository permissions:
  - Contents: Read/Write (Required for updating status.md, PRD.md, and auxiliary docs)
  - Issues: Read/Write (for task extraction from status.md)
  - Pull requests: Read (optional for diff visualization)
  - Metadata: Read

### Permission Rationale
- **Contents R/W**: Essential for the core functionality - reading existing documentation and writing updates to status.md, PRD.md, and auxiliary files
- **File Restriction**: While we need full Contents access for the MVP, future iterations could implement:
  - App-level filtering to only modify `*.md` files
  - Ignore non-markdown files in the UI
  - Add validation layer before write operations
- **Security Note**: For MVP simplicity, we accept broader permissions with the understanding that:
  - All operations are user-initiated and previewed
  - Changes are auditable through Git history
  - Users explicitly install the app knowing its purpose
- Webhooks events consumed:
  - `installation`
  - `installation_repositories`

### Flows
1) Install App
- User clicks “Install GitHub App” → GitHub install page → selects repos.
- GitHub redirects back; we rely on webhooks to sync installations.

2) Sync Installations and Repositories
- Webhook handler verifies signature (HMAC SHA-256) and upserts:
  - `installations(installation_id, account_login, account_type)`
  - `installation_repositories(installation_id, repo_id, full_name, private, default_branch)`

3) Repo Picker
- Server queries Supabase for repos by installations linked to the user (via `project_members` or explicit link), returns list to UI.

4) Actions on a Repo
- For file operations, server-side flow:
  - Generate App JWT using App ID + private key (env secret)
  - `POST /app/installations/{installation_id}/access_tokens`
  - Use token with Octokit REST for file read/write
  - Cache token in Redis with 90s TTL for performance (reduces API calls)

### Identity and Access
- Identity is handled by Supabase Auth (GitHub or Email Magic Link). Users without GitHub accounts can still collaborate in Synapse; GitHub remains the source of truth for the repo.
- Project access is controlled in `project_members` (no GitHub membership verification in MVP). Optional: verify GitHub access at join time later.

### Security
- Never store user GitHub tokens. Store only App credentials as env vars.
- Installation tokens are short-lived (1 hour validity); cache for 90s in Redis for performance.
- Webhooks: verify signature (HMAC SHA-256) and handle idempotently.
- Token caching trade-off: 90s window where revoked permissions might still work, accepted for MVP simplicity.
- All write operations require user confirmation through preview UI.

### SDKs
- `@octokit/app` for App JWT + installation tokens
- `@octokit/rest` for GitHub REST calls


