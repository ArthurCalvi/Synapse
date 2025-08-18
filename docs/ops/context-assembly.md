## Context Assembly & Caching (Status + PRD + Aux)

### Goals
- Provide LLMs with the smallest, most relevant context window for accurate edits.
- Keep interactive UX fast (cache), while ensuring source-of-truth consistency (GitHub).

### Sources
- `status.md` (canonical)
- `PRD.md` (detailed requirements)
- Auxiliary docs (architecture, decisions, API specs)
- Recent alignment session artifacts (analyses, diffs)

### Strategy
1) Prompt Caching (Provider Only)
   - Use provider prompt caching (Gemini/OpenAI/Anthropic) to reuse prior chunks.
   - No KV store. Freshness handled by embedding repo:branch:file:sha in cache keys.

2) Retrieval
   - For a given task (e.g., edit `tasks`), include only the needed sections + nearby context (±1 section) from `status.md`.
   - PRD inclusion is gated by a small “context router” LLM (cheap model) that selects relevant PRD sections by title/embedding.
   - Auxiliary files: selected on-demand by the router when strong lexical overlap with the target section or task.

3) Router LLM
   - Inputs: task spec (target section, brief), recent diff summaries, section titles of PRD and aux docs.
   - Outputs: list of section ids to include.
   - Guardrails: max token budget; prefer contract sections; include PRD only when high-confidence.

4) Consistency
   - Build cache keys from latest commit sha; new sha naturally invalidates provider cache.

5) API & Infra
   - Caching: provider prompt caching only; cache keys include latest sha.
   - Embeddings: small local index (e.g., pgvector in Supabase) for PRD/aux headings to speed router.

### Inclusion Policies (MVP)
- Always include: status target section; frontmatter meta; changelog tail (last N entries) for context.
- Include PRD: only sections the router flags; cap to 2 sections.
- Include aux: only 0–1 doc the router flags.

### Observability
- Log context size (tokens), provider cache key hits, router decisions, and edit outcomes (pass/fail validator).

- Cache stale → new sha invalidates provider cache key automatically.
- Router over-inclusion → token overflow; fallback to status-only.
- Router under-inclusion → low-quality edits; collect feedback to retrain/rule-tune.

### Token Budget
- Cap assembled context at ~10–15k tokens. Prefer: target section (hard), adjacent section (soft), 1–2 PRD sections (soft), 0–1 aux doc (soft). Truncate long sections by paragraph with ellipses.

### Router Model
- Default: Gemini 2.5 Flash; pure LLM selection of PRD/aux sections under the token cap.


