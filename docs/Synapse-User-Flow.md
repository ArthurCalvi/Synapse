# Synapse User Flow: Document to Contract Update

## Complete Flow Diagram

```mermaid
graph TD
    A[User Drags Document] --> B[Drop Zone Detection]
    B --> C{Auto File Type Detection}
    
    C -->|Audio| D[AssemblyAI Transcription]
    C -->|PDF| E[PDF Text Extraction]
    C -->|Markdown| F[Direct Processing]
    
    D --> G[Gemini 2.5 Pro Analysis<br/>1M Token Context]
    E --> G
    F --> G
    
    G --> H[Load status.md + PRD.md +<br/>Relevant Auxiliary Files]
    H --> I[GPT-5 Quiz Generation<br/>with Reasoning]
    I --> J[Generate Form JSON]
    
    J --> K[User Sees Clean Form]
    K --> L{Fill Checkboxes/<br/>Radio/Text Fields}
    
    L -->|Optional Comments| M[Add Clarifications]
    M --> N[Submit Form]
    L -->|Direct Submit| N
    
    N --> O[Claude Sonnet 4<br/>text_editor Tool]
    O --> P[Generate Full Diff]
    
    P --> Q[Preview Changes]
    Q --> R{User Confirms?}
    R -->|Modify| K
    R -->|Accept| S[Commit to GitHub]
    
    S --> T[Update Version History]
    T --> U[Create Highlights]
    U --> V[Extract Tasks]
    V --> W[Update Complete]
```

## Detailed Step-by-Step

### 1. Document Upload (0:00)
**User Action**: Drags any document into drop zone
**System Response**: 
- Auto-detects file type by extension
- Shows upload progress with percentage
- Creates job in `ai_alignment_sessions`
- Visual indicator: Upload progress bar

### 2. Initial Processing (0:00 - 0:30)
**Background Process**:
```javascript
// Supabase Edge Function
async function processDocument(jobId, fileUrl, fileType) {
  updateStatus(jobId, 'processing');
  
  let text;
  switch(fileType) {
    case 'audio':
      text = await assemblyAI.transcribe(fileUrl);
      break;
    case 'pdf':
      text = await extractPdfText(fileUrl);
      break;
    case 'markdown':
      text = await fetch(fileUrl).then(r => r.text());
      break;
  }
  
  return text;
}
```

### 3. Gemini 2.5 Pro Analysis (0:30 - 0:45)
**AI Process**:
```javascript
const analysis = await gemini25Pro.analyze({
  document: processedText,
  contract: fullContractContent, // Always included
  auxiliaryDocs: intelligentlySelectedDocs, // Based on content relevance
  maxTokens: 1000000, // 1M context window
  prompt: `
    Analyze this document in context of the project contract.
    Extract key decisions, changes, and action items.
    Identify which auxiliary documents are relevant.
    Return as structured JSON:
    {
      "key_points": [...],
      "affected_sections": [...],
      "new_requirements": [...],
      "unclear_items": [...],
      "relevant_auxiliary": [...]
    }
  `
});
```

### 4. GPT-5 Quiz Generation (0:45 - 1:00)
**AI Process**:
```javascript
const quizSchema = await gpt5.generateQuiz({
  analysis: geminiAnalysis,
  statusDoc: currentStatus,
  prdDoc: currentPRD,
  prompt: `
    Generate a clean, form-based quiz (NOT conversational).
    Create targeted questions to clarify:
    - Where updates should go
    - How to handle conflicts
    - What additional context is needed
    
    Return as structured JSON:
    {
      "quiz": [{
        "id": "q1",
        "type": "single_choice|multi_choice|text_optional",
        "question": "How should this timeline change be reflected?",
        "options": [
          {"value": "update_main", "label": "Update main timeline"},
          {"value": "add_note", "label": "Add note but keep original"}
        ],
        "optional_comment": true
      }],
      "estimated_time": "2 minutes"
    }
  `
});
```

### 5. User Alignment Form (1:00 - 2:00)
**User Sees**:
```
┌─ Contract Update Alignment ──────────────────┐
│                                              │
│  Progress: ●●●○○○○  Step 3 of 7              │
│                                              │
│  📋 We identified 3 key updates:             │
│                                              │
│  1. Timeline Acceleration                    │
│     How should this be reflected?            │
│     ◉ Update main timeline in contract       │
│     ○ Add note but keep original date        │
│     ○ Create risk in auxiliary doc           │
│     💬 Add context (optional)                │
│                                              │
│  2. New Billing API Endpoint                 │
│     Select documentation locations:          │
│     ☑ status.md - Tasks section              │
│     ☐ PRD.md - API Specification            │
│     ☐ /auxiliary/changelog.md               │
│                                              │
│  3. Design System Color Update               │
│     This needs clarification:                │
│     [________________________]               │
│                                              │
│  [Submit Responses] [Save Draft]             │
│                                              │
└──────────────────────────────────────────────┘
```

### 6. Claude Sonnet 4 Writing (2:00 - 2:15)
**AI Process**:
```javascript
const updates = await claudeSonnet4.generateUpdates({
  tool: 'text_editor_20250728',
  statusDoc: currentStatus,
  prdDoc: currentPRD,
  auxiliaryFiles: relevantDocs,
  quizResponses: userFormData,
  instructions: `
    Using the text_editor tool:
    - Apply updates based on quiz responses
    - Preserve existing document structure
    - Add new information without removing context
    - Maintain consistency across all documents
    - Update both status.md, PRD.md and relevant auxiliary files
  `
});

// Visual indicator: "Claude is updating documents..."
```

### 7. Preview & Confirm (2:15 - 2:30)
**User Sees Full Diff**:
```diff
┌─ Contract Update Preview ────────────────────┐
│                                              │
│  📄 status.md (3 changes)                    │
│                                              │
│  ## Timeline                                 │
│  - Delivery: March 15, 2025                 │
│  + Delivery: March 1, 2025                  │
│  + Note: Accelerated by 2 weeks per meeting │
│                                              │
│  ## API Specification                        │
│  + ### Billing Endpoint                      │
│  + GET /api/v1/billing/usage                │
│  + Returns current usage metrics            │
│                                              │
│  📄 /auxiliary/api-spec.md (1 change)       │
│                                              │
│  ## Endpoints                                │
│  + See contract.md for billing endpoint     │
│                                              │
│  ━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━   │
│                                              │
│  [✓ Accept & Commit] [✏️ Modify] [✗ Cancel]  │
│                                              │
└──────────────────────────────────────────────┘
```

### 8. GitHub Commit (2:30 - 2:35)
**Visual Indicator**: "Committing to GitHub..."
**System Process**:
```javascript
await github.updateFile({
  owner: repoOwner,
  repo: repoName,
  path: 'contract.md',
  message: `Update contract via Synapse\n\nCo-authored-by: ${user.name} <${user.email}>`,
  content: Base64.encode(updatedContract),
  sha: currentSha
});
```

### 9. Post-Update Actions (2:35 - 2:45)
**System Process**:
1. **Create Highlights**:
   ```javascript
   for (const change of diffChanges) {
     await createHighlight({
       project_id: projectId,
       user_id: userId,
       file_path: 'contract.md',
       line_start: change.lineStart,
       line_end: change.lineEnd,
       author_color: user.color
     });
   }
   ```

2. **Extract & Create Tasks**:
   ```javascript
   const tasks = await extractTasks(updatedContract);
   for (const task of tasks) {
     await github.createIssue({
       title: task.title,
       body: `Extracted from contract.md by Synapse\n\n${task.context}`,
       labels: ['synapse', 'contract-task']
     });
   }
   ```

### 10. Completion Feedback (2:45)
**User Sees**:
```
┌─────────────────────────────────────────────┐
│                                             │
│        ✅ Contract Update Complete!         │
│                                             │
│  📊 Summary:                                │
│  • 2 sections modified in contract.md      │
│  • 1 auxiliary file updated                │
│  • 3 new tasks extracted                   │
│  • Version 1.2.3 created                    │
│                                             │
│  🎉 Nice work! Your team can now see        │
│     the updates with color highlights       │
│                                             │
│  [View Contract] [See History] [New Update] │
│                                             │
└─────────────────────────────────────────────┘
```

**Micro-animations**:
- Progress badges fill up
- Satisfying check mark animation
- Subtle celebration effect

## State Transitions

```typescript
type JobStatus = 
  | 'uploading'
  | 'processing'    // Transcription/extraction
  | 'analyzing'     // Gemini
  | 'reasoning'     // o3
  | 'aligning'      // Waiting for user
  | 'writing'       // Claude
  | 'confirming'    // Preview
  | 'updating'      // GitHub
  | 'complete'
  | 'failed';
```

## Error Handling

Each step includes rollback capability:
- Failed transcription → Retry with different service
- Failed analysis → Fallback to simpler extraction
- GitHub conflict → Show merge UI
- Timeout → Save progress for resumption

## Visual Status Indicators

Each step has clear visual feedback:

1. **Upload**: Progress bar with percentage
2. **Transcription**: Animated waveform (if audio)
3. **Gemini Analysis**: "Analyzing document..." with spinner
4. **o3 Quiz Generation**: "Preparing questions..." with progress
5. **User Quiz**: Progress indicator showing question X of Y
6. **Claude Update**: "Updating documents..." with activity indicator
7. **GitHub Commit**: "Committing changes..." with progress

## Performance Targets

- Document upload: < 5 seconds
- Full AI pipeline: < 60 seconds
- User quiz completion: No timeout (save draft available)
- GitHub update: < 5 seconds
- Total flow: 2-3 minutes typical

## Progressive Complexity

### First Time User
- Detailed explanations in quiz
- More guidance text
- Suggested responses

### Experienced User (5+ updates)
- Streamlined quiz
- Fewer explanations
- Batch operations
- Keyboard shortcuts

### Power User (20+ updates)
- Minimal quiz (AI learns patterns)
- Direct edit mode available
- Custom automation rules