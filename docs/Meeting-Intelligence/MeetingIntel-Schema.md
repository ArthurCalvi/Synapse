# DocumentIntel Schema Specification

## Overview

The DocumentIntel schema (formerly MeetingIntel) defines the structured output format for all document analysis in Synapse, supporting any document type: meeting transcriptions, PDFs, markdown files, presentations, research papers, design docs, or planning documents. This schema ensures consistent extraction of actionable intelligence that flows directly into GitHub contract files (status.md + PRD.md).

## Core Schema Structure

```typescript
interface DocumentIntel {
  // Metadata
  metadata: {
    sourceType: 'audio_transcription' | 'pdf' | 'markdown' | 'text' | 'presentation' | 'research_paper' | 'design_doc' | 'planning_doc' | 'paste_content';
    processingDate: string;
    sourceUrl?: string;
    fileName?: string;
    duration?: number; // for audio/video in seconds
    participants?: string[];
    confidence: number; // 0-1 score for AI extraction confidence
  };

  // Core Intelligence Extraction
  intelligence: {
    // Strategic Decisions Made
    decisions: Decision[];
    
    // Actionable Tasks Identified
    tasks: Task[];
    
    // Open Questions Requiring Answers
    questions: Question[];
    
    // Project Status Updates
    statusUpdates: StatusUpdate[];
    
    // Product Requirement Changes
    requirementUpdates: RequirementUpdate[];
    
    // Technical Specifications or Constraints
    technicalNotes: TechnicalNote[];
    
    // Risks or Blockers Identified
    risks: Risk[];
    
    // Key Insights or Observations
    insights: Insight[];
  };

  // Contract File Updates
  contractUpdates: {
    statusMd: ContractUpdate[];
    prdMd: ContractUpdate[];
    auxiliary: AuxiliaryFile[];
  };

  // Raw Processed Content
  processedContent: {
    fullTranscript?: string;
    summary: string;
    keyMoments?: KeyMoment[]; // timestamps for audio/video
  };
}
```

## Detailed Type Definitions

### Decision
```typescript
interface Decision {
  id: string;
  description: string;
  madeBy?: string[];
  rationale?: string;
  impact: 'high' | 'medium' | 'low';
  category: 'technical' | 'product' | 'process' | 'business';
  timestamp?: string;
  contractSection: 'status' | 'prd' | 'auxiliary';
}
```

### Task
```typescript
interface Task {
  id: string;
  title: string;
  description: string;
  assignee?: string;
  priority: 'critical' | 'high' | 'medium' | 'low';
  dueDate?: string;
  dependencies?: string[];
  githubIssue?: {
    create: boolean;
    labels?: string[];
    milestone?: string;
  };
  status: 'pending' | 'in_progress' | 'blocked' | 'completed';
}
```

### Question
```typescript
interface Question {
  id: string;
  question: string;
  context: string;
  urgency: 'immediate' | 'soon' | 'eventual';
  assignedTo?: string[];
  relatedDecisions?: string[]; // IDs of related decisions
}
```

### StatusUpdate
```typescript
interface StatusUpdate {
  id: string;
  section: 'vision' | 'current_state' | 'active_tasks' | 'recent_decisions' | 'next_steps';
  content: string;
  changeType: 'addition' | 'modification' | 'removal';
  justification: string;
}
```

### RequirementUpdate
```typescript
interface RequirementUpdate {
  id: string;
  requirementType: 'functional' | 'non_functional' | 'technical' | 'business';
  originalRequirement?: string;
  updatedRequirement: string;
  reason: string;
  impact: string[];
}
```

### TechnicalNote
```typescript
interface TechnicalNote {
  id: string;
  category: 'architecture' | 'implementation' | 'integration' | 'performance' | 'security';
  title: string;
  description: string;
  codeReference?: string;
  documentIn: 'status' | 'prd' | 'auxiliary';
}
```

### Risk
```typescript
interface Risk {
  id: string;
  description: string;
  probability: 'high' | 'medium' | 'low';
  impact: 'critical' | 'major' | 'minor';
  mitigation?: string;
  owner?: string;
  deadline?: string;
}
```

### Insight
```typescript
interface Insight {
  id: string;
  observation: string;
  implication: string;
  actionable: boolean;
  relatedTo?: string[]; // IDs of related items
}
```

### ContractUpdate
```typescript
interface ContractUpdate {
  section: string;
  operation: 'append' | 'replace' | 'insert' | 'delete';
  content: string;
  position?: 'beginning' | 'end' | 'after' | 'before';
  reference?: string; // for positioned inserts
}
```

### AuxiliaryFile
```typescript
interface AuxiliaryFile {
  fileName: string;
  folderPath: string;
  content: string;
  format: 'markdown' | 'json' | 'yaml';
  purpose: string;
}
```

### KeyMoment
```typescript
interface KeyMoment {
  timestamp: number; // seconds from start
  type: 'decision' | 'task' | 'question' | 'insight';
  description: string;
  referenceId: string; // ID of the related item
}
```

## Processing Pipeline Integration

### 1. Input Processing
- Audio transcription via AssemblyAI
- PDF/document text extraction
- Direct text/markdown input

### 2. Intelligence Extraction (Gemini 2.5 Pro)
- Parse content into structured MeetingIntel schema
- Identify all intelligence categories
- Extract relationships between items

### 3. Reasoning Layer (GPT-5)
- Validate extracted intelligence
- Generate contract update proposals
- Create alignment questions for user approval

### 4. Writing Layer (Claude Sonnet 4)
- Format final updates for status.md and PRD.md
- Generate auxiliary documentation
- Ensure consistency with existing contract

## Storage and Retrieval

### Document Storage Structure
```
/project-documents/
├── /analyzed/
│   ├── 2025-01-15-meeting-standup.json
│   ├── 2025-01-16-client-review.json
│   └── 2025-01-17-technical-spec.json
├── /raw/
│   ├── transcripts/
│   ├── pdfs/
│   └── markdown/
└── /auxiliary/
    ├── technical-decisions.md
    ├── meeting-notes-archive.md
    └── risk-register.md
```

### Database Schema
```sql
-- Store analyzed documents
CREATE TABLE analyzed_documents (
  id UUID PRIMARY KEY,
  project_id UUID REFERENCES projects(id),
  source_type TEXT NOT NULL,
  meeting_intel JSONB NOT NULL, -- Full MeetingIntel object
  created_at TIMESTAMP DEFAULT NOW(),
  created_by UUID REFERENCES users(id),
  
  -- Indexes for searching
  INDEX idx_project_documents ON analyzed_documents(project_id),
  INDEX idx_intel_decisions ON analyzed_documents USING gin((meeting_intel->'intelligence'->'decisions')),
  INDEX idx_intel_tasks ON analyzed_documents USING gin((meeting_intel->'intelligence'->'tasks'))
);
```

## Usage Examples

### Any Document → Contract Update
```javascript
// Input: Any document type (meeting transcription, PDF research, etc.)
const documentContent = "From our user research analysis, we discovered 3 critical pain points...";

// Output: DocumentIntel
{
  metadata: {
    sourceType: 'research_paper',
    processingDate: '2025-01-15T10:30:00Z',
    author: 'Research Team',
    confidence: 0.92
  },
  intelligence: {
    decisions: [{
      id: 'dec_001',
      description: 'Pivot authentication from OAuth to Magic Links',
      madeBy: ['Arthur'],
      rationale: 'Simplifies user onboarding for non-technical users',
      impact: 'high',
      category: 'technical'
    }],
    tasks: [{
      id: 'task_001',
      title: 'Implement Magic Link authentication',
      assignee: 'Mike',
      priority: 'high',
      githubIssue: {
        create: true,
        labels: ['enhancement', 'auth']
      }
    }]
  },
  contractUpdates: {
    statusMd: [{
      section: 'Recent Decisions',
      operation: 'append',
      content: '- **2025-01-15**: Pivoted to Magic Link authentication for improved UX'
    }]
  }
}
```

## Flexibility and Extensions

The schema is designed to be flexible:

1. **Custom Fields**: Each project can define additional fields in auxiliary documents
2. **Dynamic Sections**: Contract sections can be project-specific
3. **Pluggable Processors**: Different document types can have specialized extractors
4. **Version Control**: All updates maintain history and can be reverted

## Success Metrics Integration

Track engagement through:
- Time spent editing documents in webapp
- Frequency of alignment approvals vs rejections  
- Task completion rates from extracted items
- Decision implementation tracking

---

*This schema serves as the backbone for Synapse's document intelligence system, ensuring all document types—from meeting notes to research papers—produce actionable, GitHub-integrated project updates.*