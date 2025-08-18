# The AI Contract System
*Making AI collaboration as clear as signing a contract*

## Overview
The AI Contract System is a framework that structures human-AI collaboration through four phases, treating the interaction like a living contract that evolves with each iteration.

## The Four Phases

### 1. Disclosure 📋
**"Reading the Contract"**
- **Status Document (status.md)**: The living project state containing:
  - Project vision and objectives
  - Current state and progress
  - Active tasks and priorities
  - Key decisions and rationale
- **PRD (PRD.md)**: Detailed requirements and specifications
  - Technical requirements
  - Implementation details
  - Success criteria
- **Auxiliary Documents**: Supporting materials in `/auxiliary` folder
  - API specifications
  - Design decisions
  - Technical documentation

### 2. Alignment 🤝
**"Negotiating Terms"**
- AI asks clarifying questions
- Human provides additional context
- Both parties agree on:
  - Specific deliverables
  - Quality standards
  - Completion criteria
- **Contract Signed**: Mutual understanding achieved

### 3. Delegation 🎯
**"Contract Execution"**
- AI works autonomously within agreed parameters
- Defined environment constraints:
  - Available tools and permissions
  - Resource limitations
  - Security boundaries
- Self-monitoring mechanisms:
  - Progress checkpoints
  - Error detection and recovery
  - Debug logs and decision rationale

### 4. Evolution 📈
**"Contract Amendment"**
- AI updates the Status and PRD documents with:
  - Updated project state
  - New or modified tasks
  - Lessons learned in changelog
  - Refined requirements in PRD
- Prepares foundation for next iteration

## Implementation Structure

### Status Document (status.md)
```markdown
---
title: Project Status
status_path: status.md
prd_path: docs/PRD.md
sections: [vision, current-state, tasks, decisions, risks, alignment-summary, changelog]
---

## Vision
[What we're building and why]

## Current State
[Where we are now]

## Tasks
| ID | Priority | Description | Status | Owner | Details |
|----|----------|-------------|--------|-------|--------|
| T1 | P0 | Task description | todo | @user | [Details](#prd-anchor) |

## Decisions
[Key choices and their rationale]

## Changelog
[History of updates and outcomes]
```

### PRD Document (PRD.md)
```markdown
# Product Requirements Document

## Overview
[Product vision and objectives]

## Technical Requirements
[Detailed specifications]

## Implementation Details
[Architecture and patterns]

## Success Criteria
[Measurable outcomes]
```

### Task Structure (within status.md)
```markdown
## Tasks
| ID | Priority | Description | Status | Owner | Details |
|----|----------|-------------|--------|-------|--------|
| T1 | P0 | Implement authentication | in_progress | @ai | [Auth Spec](PRD.md#authentication) |
| T2 | P1 | Design database schema | todo | @human | [DB Design](PRD.md#database) |
```

Tasks link to detailed specifications in the PRD, keeping the status document concise while maintaining full context availability.

## The Contract Lifecycle

### Initial Contract (Project Start)
1. Human creates initial status.md and PRD.md
2. First alignment session is comprehensive
3. AI learns project structure and vision

### Iteration Contracts (Ongoing Work)
1. AI reads current status.md and PRD.md
2. Human provides document/audio update
3. AI generates alignment questions
4. Execute approved changes
5. Update status.md with new state

### Contract Evolution
- Each iteration adds precision
- Preferences become patterns
- Implicit knowledge becomes explicit
- Future contracts become more efficient

## Why This Works

### For Humans
- **Familiar metaphor**: Everyone understands contracts
- **Clear expectations**: No surprises
- **Progressive trust**: Start small, expand scope
- **Documented history**: See how decisions evolved

### For AI
- **Structured context**: Clear information hierarchy
- **Explicit boundaries**: Know what's allowed
- **Learning mechanism**: Systematic knowledge capture
- **Error recovery**: Clear fallback procedures

## Getting Started

1. **Create your Status and PRD documents**
   - Initialize status.md with project vision
   - Define requirements in PRD.md
   - Set up auxiliary folder for supporting docs

2. **Write your first Task Contract**
   - Keep it small and specific
   - Over-communicate initially
   - Include debug instructions

3. **Run the cycle**
   - Disclosure → Alignment → Delegation → Evolution
   - Review updates to Core Context
   - Refine for next iteration

## Examples

### Good Contract Scope
"Update the login component to use our new design system, maintaining all current functionality"

### Poor Contract Scope
"Make the app better"

### Good Evolution Entry
"Learned: Component updates should always check for existing tests. Added test-running step to standard workflow."

### Poor Evolution Entry
"Task completed"

---

*The goal: Make working with AI as straightforward as hiring a contractor - clear terms, defined scope, and systematic improvement over time.*