## AI Pipeline

### Overview
- Audio: AssemblyAI (transcribe) → Gemini 2.5 Pro (analyze) → GPT-5 with reasoning (generate questions) → Claude Sonnet 4 text_editor (write updates)
- PDF/Markdown: Gemini 2.5 Pro (parse/analyze) → GPT-5 with reasoning → Claude Sonnet 4 text_editor

### Rules
- Retries only (no model fallback substitution). If a step fails after N retries, session is marked with error and surfaced in UI.
- Input limits: audio ≤ 100MB; docs ≤ 25MB.
- Store all analyses, prompts (redacted), and outputs in Supabase Storage and reference in DB for chronological retrieval.

### Retry Logic
- **Retry Strategy**: Exponential backoff with jitter
- **Max Retries**: 3 attempts per AI model call
- **Backoff Formula**: `delay = min(1000 * 2^attempt + random(0, 1000), 30000)` ms
- **Retry Conditions**:
  - Network timeouts or connection errors
  - 429 (Rate Limit) responses - wait for specified retry-after header
  - 503 (Service Unavailable) responses
  - 500/502/504 responses (transient server errors)
- **Non-Retryable Errors**:
  - 400 (Bad Request) - invalid input
  - 401/403 (Auth errors) - credential issues
  - 404 (Not Found) - wrong endpoint
  - 422 (Unprocessable Entity) - validation errors
- **Error Handling**: 
  - Log all retry attempts with timestamps
  - Surface final errors to user with clear message
  - Store error details in `ai_alignment_sessions.error_details`

### Steps
1) Ingest
  - Upload via signed URL to Supabase Storage; create `ai_alignment_session` with status `processing`.
2) Transcribe (if audio)
  - AssemblyAI; save transcript file and metadata.
3) Analyze
  - Gemini 2.5 Pro for document understanding and extraction.
4) Reason
  - GPT-5 with reasoning capabilities to derive alignment questions and change intents.
5) Write
  - Claude Sonnet 4 text_editor tool generates updates to `status.md` and `PRD.md`.
6) Persist
  - Save artifacts to Storage; update session with references and `complete`.

### Diff Application
- Synapse prepares a preview; applying changes writes via GitHub App to `status.md`, `PRD.md`, and auxiliary files on the selected repo/branch.
- MVP: No PR creation; direct commit or save draft proposal (configurable per project).


