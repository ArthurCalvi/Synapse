# Auxiliary Document Structure Specification

## Overview

Auxiliary documents in Synapse provide flexible, project-specific documentation that complements the core contract files (status.md and PRD.md). These documents are automatically generated and maintained based on analyzed meeting content and document uploads.

## Repository Structure

```
/[repository-root]/
├── status.md                 # Core project status
├── PRD.md                    # Product requirements
└── auxiliary/                # Flexible auxiliary documents
    ├── decisions/            # Decision logs
    │   ├── technical.md      # Technical decisions
    │   ├── product.md        # Product decisions
    │   └── process.md        # Process decisions
    ├── meetings/             # Meeting archives
    │   ├── 2025-01-15-standup.md
    │   ├── 2025-01-16-client-review.md
    │   └── index.md         # Meeting index with links
    ├── analysis/             # Document analysis outputs
    │   ├── competitive-analysis.md
    │   ├── user-research.md
    │   └── technical-feasibility.md
    ├── risks/                # Risk tracking
    │   └── risk-register.md
    └── tasks/                # Task breakdowns
        ├── backlog.md
        └── sprint-plans.md
```

## Document Types

### 1. Decision Logs
Automatically extracted from meetings and organized by category.

```markdown
# Technical Decisions

## 2025-01-15: Authentication Method
**Decision**: Switch from OAuth to Magic Links
**Made by**: Arthur
**Rationale**: Simplifies onboarding for non-technical users
**Impact**: High - requires auth system rewrite
**Source**: [Standup Meeting](../meetings/2025-01-15-standup.md)
```

### 2. Meeting Archives
Structured summaries of processed meetings with extracted intelligence.

```markdown
# Client Review - 2025-01-16

## Participants
- Arthur (Tech Lead)
- Sarah (Designer)
- Client Team

## Key Decisions
- Approved new dashboard design
- Delayed mobile app to Phase 2

## Action Items
- [ ] Implement dashboard by Jan 30 (Arthur)
- [ ] Create mobile mockups for Phase 2 (Sarah)

## Risks Identified
- Timeline pressure for dashboard implementation

## Full Transcript
[Link to original transcript in storage]
```

### 3. Analysis Documents
Deep-dive documents created from uploaded PDFs or extensive discussions.

```markdown
# Competitive Analysis

## Overview
Analysis based on [market research document](link) uploaded 2025-01-10

## Key Competitors
### Fireflies.ai
- Strength: Meeting transcription
- Weakness: No project integration
- Opportunity: We provide context persistence

[Additional sections auto-generated from analysis]
```

### 4. Risk Register
Consolidated view of all identified risks across meetings and documents.

```markdown
# Risk Register

| Risk | Probability | Impact | Mitigation | Owner | Status |
|------|------------|--------|------------|-------|--------|
| Dashboard timeline | High | Critical | Add developer | Arthur | Active |
| API rate limits | Medium | Major | Implement caching | Mike | Mitigated |
```

### 5. Task Breakdowns
Detailed task planning extracted from meetings and refined through AI.

```markdown
# Sprint Backlog

## Sprint 5 (Jan 15-29)

### High Priority
- [ ] Magic Link authentication (#23)
  - Backend implementation
  - Frontend flow
  - Email templates
  
### Medium Priority
- [ ] Dashboard v1 (#24)
  - Data aggregation
  - UI components
```

## Storage Strategy

### In GitHub Repository
All auxiliary documents are committed directly to the repository's `/auxiliary` folder:
- Version controlled alongside code
- Accessible to all team members
- Searchable through GitHub
- Can be edited manually if needed

### In Synapse Database
Metadata and relationships stored in Supabase:

```sql
CREATE TABLE auxiliary_documents (
  id UUID PRIMARY KEY,
  project_id UUID REFERENCES projects(id),
  file_path TEXT NOT NULL, -- e.g., 'auxiliary/decisions/technical.md'
  document_type TEXT, -- 'decision', 'meeting', 'analysis', 'risk', 'task'
  last_updated TIMESTAMP,
  update_source TEXT, -- 'meeting_processing', 'document_upload', 'manual_edit'
  metadata JSONB, -- Flexible metadata per document type
  
  INDEX idx_project_docs ON auxiliary_documents(project_id, document_type)
);
```

### In Supabase Storage
Original source documents stored for reference:

```
/projects/{project_id}/
├── /uploads/           # Original uploaded files
│   ├── meeting-audio-2025-01-15.mp3
│   └── competitor-analysis.pdf
├── /transcripts/       # Processed transcriptions
│   └── meeting-2025-01-15.txt
└── /processed/         # MeetingIntel JSON outputs
    └── meeting-2025-01-15.json
```

## Flexibility Features

### 1. Custom Document Types
Projects can define additional document types based on needs:
- API documentation
- Design systems
- Customer feedback logs
- Performance metrics

### 2. Dynamic Folder Structure
AI can create new folders as needed based on project evolution:
```javascript
// Example: AI detects need for API docs
if (needsApiDocs && !exists('auxiliary/api')) {
  createFolder('auxiliary/api');
  createDocument('auxiliary/api/endpoints.md');
}
```

### 3. Cross-Referencing
Documents automatically link to related content:
- Decisions link to source meetings
- Tasks link to decisions that created them
- Risks link to mitigation tasks

### 4. Template System
Each document type has a base template that AI follows:

```typescript
interface DocumentTemplate {
  type: string;
  sections: Section[];
  metadata: MetadataFields[];
  linkingRules: LinkRule[];
}
```

## Update Workflow

### 1. Meeting Processing
```
Meeting Audio → Transcription → MeetingIntel → Document Updates
                                                ↓
                                    Updates auxiliary/ files
                                    Updates status.md
                                    Updates PRD.md
```

### 2. Document Analysis
```
Upload PDF → Text Extraction → Analysis → Auxiliary Document
                                          ↓
                              Create/Update relevant auxiliary file
```

### 3. Manual Edits
Users can edit auxiliary documents directly in GitHub or through Synapse UI:
- Changes tracked in git history
- Synapse reads latest version on next access
- AI considers manual edits in future updates

## Web Application Access

### Viewing
- All auxiliary documents viewable in Synapse web app
- Rendered with syntax highlighting and formatting
- Searchable across all documents
- Filterable by type, date, author

### Editing
- In-app editor for quick edits
- Time tracking for metrics ("time spent editing")
- Collaborative editing with locks
- Preview before committing to GitHub

### Navigation
```
Project Dashboard
├── Status & PRD (main view)
├── Auxiliary Documents
│   ├── Recent Updates
│   ├── By Category
│   │   ├── Decisions
│   │   ├── Meetings
│   │   └── Analysis
│   └── Search
└── Upload/Paste Interface
```

## Benefits of This Structure

1. **Flexibility**: Projects can evolve their documentation organically
2. **Discoverability**: Everything in one place, version controlled
3. **Integration**: Tight coupling with status.md and PRD.md
4. **Persistence**: All context preserved and searchable
5. **Collaboration**: Team members can contribute in their preferred way
6. **Metrics**: Track engagement through edit time and access patterns

## Example Use Cases

### Startup CTO
- Pastes daily standup transcription
- Automatically updates `auxiliary/meetings/` with summary
- Extracts decisions to `auxiliary/decisions/technical.md`
- Updates tasks in status.md

### Agency Technical Director
- Uploads client meeting recording
- Creates `auxiliary/meetings/client-review.md`
- Extracts requirements to PRD.md
- Updates risks in `auxiliary/risks/risk-register.md`

### Engineering Manager
- Uploads competitive analysis PDF
- Creates `auxiliary/analysis/competitive-analysis.md`
- Updates product strategy in status.md
- Links insights to decision logs

---

*This flexible auxiliary document system ensures all project intelligence is captured, organized, and accessible while maintaining the simplicity of GitHub-based version control.*