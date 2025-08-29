# Synapse v0.1 - Product Requirements Document

## Executive Summary

Synapse provides AI-powered project intelligence for technical teams, eliminating the "human context router" role that technical leaders often play. It transforms any document—meeting transcriptions, PDFs, markdown files, presentations, or research papers—into living GitHub documentation (status.md + PRD.md), maintaining a single source of truth that keeps teams aligned without constant clarification meetings.

## Vision

"Stop being the human context router. Let AI maintain project state while you focus on decisions."

Synapse serves technical leaders wearing multiple hats by:
- Converting any document type into updated project documentation via AI analysis
- Using AI to extract decisions, tasks, risks, and insights from diverse content sources
- Maintaining living GitHub documentation that serves as the single source of truth
- Eliminating the overhead of context gathering and information routing across document types

## Target Audience

### Primary Users: Technical Leaders Wearing Multiple Hats
- **CTO/Tech Leads** at startups (5-20 people)
- **Senior Engineers** doing PM work
- **Technical Founders** managing product and engineering
- **Engineering Managers** at mid-size companies
- **Freelance Developers** managing client projects
- **Agency Technical Directors** coordinating teams

### Team Size
- Optimized for teams of 2-5 people initially
- Scalable to larger teams with seat-based pricing

### Key Pain Points Addressed
- Spending 10+ hours/week as "human context router" across different document types
- Constant "what did we decide?" questions spanning meetings, research, and planning docs
- Manual documentation updates after processing any new information source
- Context loss between different information inputs and implementation
- Multiple disconnected AI tools without persistence across document formats

### Ideal Customer Profile (ICP) Summary
- Founders in incubators/accelerators (Entrepreneur First, YC, Station F) who want speed without process bloat.
- Small squads of 5–10 people lacking a scrum master or tolerance for heavy JIRA/Confluence.
- Technical leads and senior ICs acting as the “human context router” across many artifacts.
- Agency/studio pods shipping prototypes for multiple stakeholders in parallel.
- See `docs/Ideal-Customer-Profile.md` for detailed ICP, adoption path, and product implications.

## Core Concept: Status + PRD

Based on the AI Contract philosophy, each project maintains:
- **status.md**: The living status containing project vision, current state, and tasks
- **PRD.md**: Detailed product requirements referenced from status tasks
- **Auxiliary documents**: Supporting materials in `/auxiliary` folder (API specs, design decisions, etc.)
- **AI-mediated updates**: All changes go through an alignment process ensuring clarity and consistency

## User Journey

### 1. Project Discovery
- User signs in (GitHub via Supabase Auth)
- Sees cards for repositories where the Synapse GitHub App is installed
- Each card shows: project name, last update, active contributors

### 2. Status Viewing
- Click project card → See status.md rendered beautifully
- Visual highlights show recent changes by team members
- Color-coded by author (persistent colors per user)
- Click to acknowledge you've seen changes

### 3. Document Update Flow

#### Step 1: Document Input
- Universal + button on every page allows adding any document type
- Supports: meeting transcriptions (paste), audio files, PDFs, markdown, presentations, research papers
- Drag-and-drop or paste interface for maximum flexibility
- Processing begins immediately with status tracking

#### Step 2: AI Processing Pipeline
```
Audio: AssemblyAI → Gemini 2.5 Pro → GPT-5 → Claude Sonnet 4
Text: Gemini 2.5 Pro → GPT-5 → Claude Sonnet 4
```
- **AssemblyAI**: Transcribes audio (if applicable)
- **Gemini**: Analyzes and extracts structured intelligence (MeetingIntel schema)
- **GPT-5**: Reasons about changes and generates alignment questions
- **Claude**: Writes final updates to status.md and PRD.md

#### Step 3: Alignment Interface
- Dynamic form generated from GPT-5's questions
- Multi-select, radio buttons, dropdowns
- Optional comment field for additional context
- Preview of proposed changes (diff view)

#### Step 4: Status Update
- Changes committed to GitHub
- New highlights appear for other users
- Tasks automatically extracted to GitHub Issues

### 5. Initialization Phase
- On first connect, Synapse scaffolds `status.md` and `PRD.md` from templates and opens a guided wizard to complete the initial content.
- Users iterate with AI to refine both files; once validated, the project enters the regular update flow.

## Technical Architecture

### Frontend
- **Stack**: Next.js + React + Shadcn UI + Tailwind
- **Auth**: Supabase Auth (GitHub provider) for identity; GitHub App for repo access
- **State**: React Query for caching, Zustand for UI state

### Backend Services
- **Database**: Supabase (PostgreSQL)
- **File Storage**: Supabase Storage
- **Background Jobs**: Supabase Edge Functions

### AI Pipeline
- **Transcription**: AssemblyAI (for audio files)
- **Document Analysis**: Gemini 2.5 Pro (context processing)
- **Reasoning**: OpenAI GPT-5 thinking (alignment questions)
- **Writing**: Anthropic Claude Sonnet 4 (status updates via text_edit)

### GitHub Integration
- **Authentication**: GitHub App installation (selected or all repos)
- **APIs**: REST for file ops (MVP). PRs/merges deferred to later phase.
- **Permissions** (App): Contents R/W, Issues R/W, Pull requests Read, Metadata Read
- **Docs**: See `docs/integrations/github.md`

### GitHub Authentication & Access
- **Identity**: Users authenticate to Synapse via Supabase Auth (GitHub provider) with minimal scopes (read:user, user:email).
- **Install App**: Users click “Install GitHub App” to grant the App access to specific repositories (or all). GitHub redirects back to Synapse.
- **Webhooks**: Handle `installation` and `installation_repositories` events to sync installations and available repos.
- **Repo picker**: UI lists repos available to the installation; user selects one to create/use a `project`.
- **Token handling**: Server creates App JWT → exchanges for short‑lived installation tokens per action; tokens are not stored.
- **SDKs**: `@octokit/app` to mint installation tokens; `@octokit/rest`/GraphQL for API calls.
 - **Non-GitHub users**: Supported via Email Magic Link; can collaborate in Synapse UI while GitHub remains source of truth.
 - **Docs**: See `docs/integrations/auth.md`

### Deployment Notes (Vercel)
- Store secrets as environment variables: App ID, App private key, client_id, client_secret, webhook secret.
- Expose server routes/functions for OAuth callback, installation token minting, and webhooks (Vercel Functions or Heroku dyno routes).
- Optional short TTL cache (e.g., Redis) for installation tokens; otherwise mint per request.
 - Prefer EU regions for Vercel, Supabase, and Redis. See `docs/deployment/vercel.md`.

### Token Caching (Redis)
- Use Upstash Redis with 90s TTL for installation tokens to reduce API calls and latency. See `docs/deployment/vercel.md#impact-of-90s-token-cache-ttl`.

## Data Models

### Supabase Schema
```sql
-- Users synchronized from GitHub
CREATE TABLE users (
  id UUID PRIMARY KEY,
  github_username TEXT UNIQUE,
  email TEXT,
  name TEXT,
  color TEXT, -- Persistent highlight color
  created_at TIMESTAMP
);

-- Projects (GitHub repositories)
CREATE TABLE projects (
  id UUID PRIMARY KEY,
  github_repo_url TEXT UNIQUE,
  status_path TEXT DEFAULT 'status.md',
  created_at TIMESTAMP
);

-- Document highlights
CREATE TABLE highlights (
  id UUID PRIMARY KEY,
  project_id UUID REFERENCES projects(id),
  user_id UUID REFERENCES users(id),
  file_path TEXT,
  line_start INTEGER,
  line_end INTEGER,
  created_at TIMESTAMP,
  acknowledged_by UUID[] DEFAULT '{}'
);

-- AI alignment sessions
CREATE TABLE ai_alignment_sessions (
  id UUID PRIMARY KEY,
  project_id UUID REFERENCES projects(id),
  user_id UUID REFERENCES users(id),
  document_url TEXT,
  status TEXT, -- 'processing', 'aligning', 'complete'
  gemini_analysis JSONB,
  gpt5_questions JSONB, -- alignment quiz from GPT-5
  error_details JSONB, -- stored error information for failed sessions
  user_responses JSONB,
  claude_diff TEXT,
  created_at TIMESTAMP
);

-- Update queue for locking
CREATE TABLE update_queue (
  id UUID PRIMARY KEY,
  project_id UUID REFERENCES projects(id),
  locked_by UUID REFERENCES users(id),
  locked_at TIMESTAMP
);
```

#### Additions for GitHub App integration
```sql
-- GitHub App installations
CREATE TABLE installations (
  installation_id BIGINT PRIMARY KEY,
  account_login TEXT,
  account_type TEXT, -- 'User' or 'Organization'
  created_at TIMESTAMP DEFAULT now()
);

-- Repositories available to each installation
CREATE TABLE installation_repositories (
  installation_id BIGINT REFERENCES installations(installation_id),
  repo_id BIGINT,
  full_name TEXT, -- owner/name
  private BOOLEAN,
  default_branch TEXT,
  updated_at TIMESTAMP DEFAULT now(),
  PRIMARY KEY (installation_id, repo_id)
);

-- Link Synapse projects to a specific installation + repo
ALTER TABLE projects
  ADD COLUMN IF NOT EXISTS installation_id BIGINT,
  ADD COLUMN IF NOT EXISTS repo_id BIGINT,
  ADD COLUMN IF NOT EXISTS repo_full_name TEXT;

-- Collaborative access within Synapse
CREATE TABLE project_members (
  project_id UUID REFERENCES projects(id),
  user_id UUID REFERENCES users(id),
  role TEXT DEFAULT 'editor',
  PRIMARY KEY (project_id, user_id)
);
```

## Key Features

### MVP (v0.1) - Personal Testing Version
- GitHub authentication and repo selection
- Universal + button on every page for document upload
- Multiple input methods: paste transcription, audio files, PDFs, markdown, presentations
- AI pipeline: Content extraction → MeetingIntel analysis → Contract updates
- Dynamic alignment/approval interface for proposed changes
- Visual highlighting system showing contributor changes and time tracking
- Automatic task extraction with status tracking (on-track, at-risk, overdue)
- Status.md + PRD.md + auxiliary files management with risk indicators
- Document analysis structured output (decisions, tasks, risks, insights, next actions)

### Future Enhancements (v0.2+)
- Multiple repository support
- Team collaboration features (5+ users)
- Meeting platform integrations (optional)
- Advanced metrics dashboard (time spent editing)
- API access for custom integrations
- Specialized outputs for different team roles

## User Interface

### Design Principles
- Clean, minimal interface
- Progressive disclosure
- Clear visual feedback
- Mobile-responsive

### Key Screens
1. **Project List**: Grid of project cards
2. **Status View**: Rendered markdown with highlights
3. **Upload Modal**: Drag-drop with processing status
4. **Alignment Form**: Dynamic questions with preview
5. **Update Lock**: Friendly "X is updating" message
 6. **Repo Picker**: Installed repos with "Manage installation" CTA
  7. **Timeline View**: Cross-project time view with task dots, assignees, and completion states

### Status Rendering & Alignment UI
- Status template, rendering rules, highlights, per-section acknowledgements, Reader Mode, and tags: `docs/ui/status-rendering.md`
- Alignment paged wizard and JSON schema: `docs/ui/alignment-form.md`
- PRD usage and rendering (template, anchors, links from tasks): `docs/ui/prd-rendering.md`
- Tasks are a table with fixed headers; link long details to PRD anchors

### PRD Usage & Rendering
- How to structure and render PRD.md and how it links to `status.md`: `docs/ui/prd-rendering.md`

### Timeline View (Dashboard)

- Purpose: Visualize how projects and their tasks are distributed across time. Quickly see who is involved and what is done, at risk, or overdue.
- Placement: Toggle between Cards and Timeline on the main dashboard. Month/Year header with week ticks; vertical Today indicator.
 - Scale: Toggle time scale 1M, 3M, 6M, 1Y; header and tick labels adapt dynamically.
- Timeframes: Week, Month, Quarter (MVP: Month with 4-week window, scrollable horizontally).
- Representation:
  - Each project is a lane (row) with a horizontal time axis.
  - Project duration as a bar with start/end markers; lane status pill (on‑track, at‑risk, in‑review, overdue).
  - Tasks are dots positioned by due date or milestone target date.
  - Dot styles: on-track (green), in-review (blue), at-risk (amber), overdue (red ring), completed (faded with check).
  - Assignees: stacked 16px avatars next to the dot; show "+N" for overflow.
  - Legend and quick filters above the timeline.
- Workload: area chart (curve with filled gradient) showing planned capacity vs load over time; visual emphasis akin to Linear.
 - Workload labels: axis guides at 0/25/50/75/100% and percentage annotations.
 - Workload modes: team aggregate (default) and per-member overlay lines; legend shows member colors/initials.
- Interactions:
  - Hover: tooltip with task title, assignees, status, due date, and link to PRD anchor / GitHub Issue.
  - Click: opens project view with the task highlighted; secondary action opens the GitHub Issue.
  - Filters: status (on-track, at-risk, in-review, overdue, completed), assignee, project.
  - Keyboard: left/right to scroll, up/down to change project lane focus.
- Data source (MVP): Read-only aggregation from GitHub Issues and Milestones
  - Use issue `assignees`, `state`, `labels`, `milestone.due_on` or `due_on` (if present).
  - If no due date, place in a "no date" bucket at the start of the lane.
  - Link long task details to PRD anchors where available.
- Workload (MVP): compute per week from sum of issue estimates (label `est:Xh` or `size:S/M/L`) mapped to team capacity; show percentage and color.
- Planning inputs: Week-by-week planning is supported via two inputs that align with the timeline grid:
  - Member capacity per week (days/week). Default derived from member FTE; can be edited week-by-week.
  - Project target allocation per week (% of team). Used as guardrails; highlights overload when planned hours exceed targets.
- Performance (MVP):
  - Compute client-side from issue lists per selected repos; lazy-load additional weeks as user scrolls.
  - Optional short TTL cache via existing token cache path; server aggregation deferred to v0.2.
- Accessibility:
  - Color + shape encodings (solid vs ring), focus outlines, ARIA labels on dots and controls.
- Success criteria:

#### Timeline Semantics (Source of Truth)
- Task start = the date the task first appears in `status.md` (Tasks table) for that project. If ambiguous, use earliest associated changelog entry referencing the task ID.
- Task end = the `Due` date in `status.md`. If missing, the task is placed at the start of the currently selected scale as an undated item.
- Parallel tasks = stacked lanes within the project's bar for overlapping time columns. The UI auto-computes the number of lanes needed.
- Per-member workload = team mode shows aggregate curve; member mode draws one line per active contributor using persistent colors/initials.
 - Canonical task format (LLM- and UI-editable):
   - Line form: `[ID] Title | Owner: @user | Due: YYYY-MM-DD | MD: <int days> | Status: <enum> | PRD: #anchor`
   - Table form (under `## Tasks`): `| ID | Title | Owner | Due | MD | Status | PRD |` with rows mirroring the same values.
   - Owner must be a GitHub handle prefixed with `@`. `Due` must be ISO date. `MD` is integer person-days.
   - LLMs MUST preserve the header order and write exactly one canonical line per task in a dedicated block for machine sync.
  - Leaders can answer "what’s landing this month and who owns it?" in under 10 seconds.

### Context Assembly & Caching
- How Synapse assembles LLM context (status + PRD + auxiliary files) with provider prompt caching and a router LLM: `docs/ops/context-assembly.md`

## Auxiliary Documentation

- Architecture: `docs/architecture/overview.md`
- GitHub Integration: `docs/integrations/github.md`
- Auth & RLS: `docs/integrations/auth.md`
- Data Model: `docs/data-model/schema-v2.md` (normalized schema)
- RLS Policies: `docs/data-model/rls-policies-v2.md`
- Unified Auth: `docs/integrations/unified-auth.md`
- AI Pipeline: `docs/ai/pipeline.md`
- Deployment (Vercel): `docs/deployment/vercel.md`
- Constraints: `docs/ops/constraints.md`

## Success Metrics

### Primary KPIs
- Time from document upload to contract update
- Number of team members actively contributing
- Reduction in "context drift" between team members

### Secondary Metrics
- Alignment form completion rate
- Highlight acknowledgment rate
- Task extraction accuracy

## Business Model

### Pricing Structure
- **Base Package**: $299/month (infrastructure bundle)
  - Includes all AI processing (4-model pipeline)
  - Up to 5 team members
  - Unlimited document processing
  - GitHub integration
- **Additional Seats**: $20/month per user (after 5)

### Value Proposition
- Replaces multiple tools: Claude ($20), ChatGPT Pro ($200), Cursor ($20), meeting tools ($20+)
- Saves 10+ hours/week for technical leaders ($750+ value at $75/hour)
- Single integrated solution vs juggling multiple AI tools
- Persistent project context vs isolated AI sessions

### Target Market
- Initial: Technical leaders at funded startups and agencies
- Expansion: Teams at AI labs (OpenAI, Anthropic) needing high-velocity execution
- Long-term: Any technical team suffering from context management overhead

## Security & Compliance

- Least-privilege via GitHub App installation (selected repositories)
- No storing of GitHub user tokens; short‑lived installation tokens minted server-side per action
- Audit trail of all AI decisions
- GDPR-compliant data handling

## Development Phases

### Phase 1: Foundation (Week 1-2)
- GitHub App setup
- Basic Next.js scaffolding
- Supabase schema implementation
- GitHub API integration

### Phase 2: Core Flow (Week 3-4)
- Document upload pipeline
- AI processing integration
- Alignment form generation
- Contract update mechanism

### Phase 3: Polish (Week 5-6)
- Highlight system
- Lock mechanism
- Error handling
- UI polish

### Pilot & Timeline Notes
- Target MVP complete by first week of September; see `docs/Pilot/DxO-Pilot-Plan.md`.
- Soft overage window in pilot to measure real AI wallet needs.
- Iterate weekly on UX and accuracy during pilot month.

## Risks & Mitigations

| Risk | Impact | Mitigation |
|------|---------|------------|
| AI latency | Poor UX | Async processing with status updates |
| Merge conflicts | Data loss | Pessimistic locking for MVP |
| AI hallucination | Bad updates | Preview + human approval required |
| GitHub API limits | Service interruption | Implement caching layer |

## Open Questions

1. Should we support private repositories in MVP?
2. How to handle binary files in contract updates?
3. Should highlighting expire after time or only on acknowledgment?
4. Rate limiting strategy for AI API calls?

---

*Synapse v0.1 - AI-powered project intelligence for technical teams*
