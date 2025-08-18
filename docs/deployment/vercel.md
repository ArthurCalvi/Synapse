## Deployment on Vercel (EU)

### Environments
- Regions: Prefer EU (match Supabase EU + Upstash EU).
- Env vars: GitHub App ID, private key, client_id, client_secret, webhook secret; Supabase URL/keys; Redis URL/token.

### Functions
- Node Serverless routes for:
  - `/api/github/webhook` (HMAC verify, idempotent upsert)
  - `/api/github/callback` (post-install redirects if needed)
  - `/api/projects/*` (repo picker, contract read/write)
- Avoid Edge for Octokit/HMAC; use Node serverless.

### Limits & Patterns
- Body size/timeouts: Keep webhook payload small; heavy work delegated to Supabase Edge Functions.
- Token caching: Upstash Redis TTL ~90s reduces token mints; if cache miss, mint new installation token.
- Uploads: Direct browser → Supabase Storage via signed URLs to bypass Vercel body limits.

### Observability
- Vercel Logs for API routes
- Supabase logs/pgBouncer metrics
- Optional: Logflare or similar

### Impact of 90s Token Cache TTL
- User: No visible change; actions are fast and consistent. If a GitHub repo’s permissions change, it can take up to ~90s to reflect in token scope.
- Backend: Fewer calls to `POST /app/installations/{id}/access_tokens)`; reduces latency and API pressure. Tokens remain short-lived; cache only stores the token string with TTL.


