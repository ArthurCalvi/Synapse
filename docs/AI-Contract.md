# AI Contract System

## Philosophy

The AI Contract represents a revolutionary approach to maintaining project documentation. Instead of static documents that quickly become outdated, Synapse creates living documentation that evolves with your project through AI-mediated updates.

### Core Principles

1. **Living Documentation**: Documents update automatically as new information arrives
2. **Human Oversight**: AI proposes changes, humans approve them
3. **Single Source of Truth**: All project knowledge consolidated in GitHub
4. **Structured Intelligence**: Consistent extraction of decisions, tasks, and insights

## Contract Structure

Each project maintains three core files:

### status.md
The living project status containing:
- **Vision**: High-level project goals and purpose
- **Current State**: What's happening now
- **Tasks**: Actionable items with owners and due dates
- **Decisions**: Key decisions made and their rationale
- **Risks**: Current risks and mitigation strategies

### PRD.md
Detailed product requirements:
- **Technical specifications**
- **Feature descriptions**
- **Architecture decisions**
- **User stories and acceptance criteria**

### /auxiliary/
Supporting documentation:
- API specifications
- Design decisions
- Research findings
- Technical deep-dives

## AI-Mediated Updates

### Processing Flow
1. **Input**: User uploads document (meeting recording, PDF, etc.)
2. **Analysis**: AI extracts structured intelligence
3. **Alignment**: Dynamic questions ensure accuracy
4. **Preview**: User reviews proposed changes
5. **Commit**: Approved changes update GitHub documentation

### Alignment Questions
AI generates contextual questions like:
- "Should this decision override the previous architecture choice?"
- "Is this task a blocker for the current sprint?"
- "Does this risk require immediate mitigation?"

### Change Tracking
- **Highlights**: Visual indicators of recent changes
- **Attribution**: Color-coded by contributor
- **Acknowledgment**: Team members acknowledge they've seen updates

## Implementation

### Document Templates
Standardized templates ensure consistency:

#### Status Template
```markdown
# Project Status

## Vision
[Project purpose and goals]

## Current State
[What's happening now]

## Tasks
| ID | Task | Owner | Due | Status |
|----|------|-------|-----|--------|
| T001 | Example task | @user | 2025-01-15 | In Progress |

## Recent Decisions
- [Decision with rationale]

## Active Risks
- [Risk with mitigation plan]
```

#### PRD Template
```markdown
# Product Requirements Document

## Overview
[Product description]

## Features
### Feature Name
- Description
- Acceptance criteria
- Technical notes

## Architecture
[System design decisions]
```

### Highlight System
Visual change tracking:
- **Green**: New additions
- **Blue**: Modifications  
- **Orange**: Important updates
- **Red**: Urgent issues or risks

### Collaborative Features
- **Multi-user editing**: Pessimistic locking prevents conflicts
- **Change notifications**: Team members alerted to updates
- **Discussion threads**: Comments and questions on specific sections

## Benefits

### For Technical Leaders
- **Reduced context switching**: No more "human router" role
- **Always current**: Documentation stays up-to-date automatically  
- **Team alignment**: Everyone sees the same information
- **Decision tracking**: Clear record of what was decided and why

### For Teams
- **Single source of truth**: No more hunting for current information
- **Clear ownership**: Tasks and decisions have clear owners
- **Risk visibility**: Potential issues surfaced early
- **Reduced meetings**: Less need for status sync meetings

## Success Stories

### Startup CTO
"Synapse eliminated 8 hours/week of documentation overhead. Our team actually reads and updates our status docs now because they're always current."

### Agency Technical Director
"Managing 5 client projects became manageable. Each project's status is crystal clear, and clients love the transparency."

### Senior Engineer
"Finally, a system that keeps up with how fast we actually work. No more stale PRDs or forgotten decisions."
