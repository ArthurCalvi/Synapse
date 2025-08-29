## Constraints & Mitigations

### Vercel
- Serverless execution time and body size limits → delegate long-running work to Supabase Edge Functions; use direct uploads.
- Cold starts → keep functions small; cache tokens briefly in Redis to reduce external calls.

### GitHub
- Rate limits → cache installation tokens and repo lists; backoff on 403/secondary rate limits.
- App visibility → show only installed repos; CTA to manage installation.

### Supabase
- RLS complexity → keep policies minimal and tested; use service role on server only.
- Storage growth → lifecycle policies for large media; cap input sizes.

### AI Providers
- Latency → async processing with status; retries with exponential backoff; no model fallback per spec.
- PDF parsing → prefer Gemini 2.5 Pro for structured extraction.


