# AI Pipeline

## Processing Chain

```
Document Input → Transcription → Analysis → Reasoning → Writing → GitHub Update
```

## Models and Roles

### 1. AssemblyAI (Audio Only)
- **Purpose**: Transcribe audio/video to text
- **Input**: Audio files up to 100MB
- **Output**: Timestamped transcript

### 2. Gemini 2.5 Pro
- **Purpose**: Document understanding and extraction
- **Input**: Text/PDF/Markdown documents (≤ 25MB)
- **Output**: Structured analysis (MeetingIntel schema)
- **Extracts**: Decisions, tasks, risks, insights, next actions

### 3. GPT-5 with Reasoning
- **Purpose**: Generate alignment questions
- **Input**: Gemini's analysis + current status.md
- **Output**: Dynamic questions for human review
- **Logic**: Determines what needs clarification before updating

### 4. Claude Sonnet 4 (text_editor)
- **Purpose**: Write actual updates
- **Input**: Analysis + user responses + current docs
- **Output**: Diff for status.md and PRD.md
- **Style**: Maintains consistent documentation format

## Pipeline Steps

### 1. Ingest
- Upload via signed URL to Supabase Storage
- Create `ai_alignment_session` with status `processing`

### 2. Transcribe (if audio)
- AssemblyAI transcription
- Save transcript file and metadata

### 3. Analyze
- Gemini 2.5 Pro for document understanding and extraction
- Extract structured intelligence using MeetingIntel schema

### 4. Reason
- GPT-5 with reasoning capabilities
- Generate alignment questions and change intents

### 5. Write
- Claude Sonnet 4 text_editor tool
- Generate updates to `status.md` and `PRD.md`

### 6. Persist
- Save artifacts to Storage
- Update session with references and mark `complete`

## Error Handling & Retries

### Retry Strategy
- **Formula**: `delay = min(1000 * 2^attempt + random(0, 1000), 30000)` ms
- **Max Retries**: 3 attempts per AI model call
- **No Fallback**: Retries only, no model substitution

### Retry Conditions
- Network timeouts or connection errors
- 429 (Rate Limit) - wait for retry-after header
- 503 (Service Unavailable)
- 500/502/504 (transient server errors)

### Non-Retryable Errors
- 400 (Bad Request) - invalid input
- 401/403 (Auth errors) - credential issues
- 404 (Not Found) - wrong endpoint
- 422 (Unprocessable Entity) - validation errors

### Error Logging
- Log all retry attempts with timestamps
- Surface final errors to user with clear message
- Store error details in `ai_alignment_sessions.error_details`

## Data Flow & Integration

1. User uploads document
2. Create `ai_alignment_session` record
3. Process through AI chain
4. Generate alignment form
5. User reviews and approves
6. Apply changes to GitHub via direct commit

## System Limits

- **Audio**: 100MB max file size
- **Documents**: 25MB max file size
- **Processing timeout**: 5 minutes
- **Concurrent sessions**: 1 per project (locking mechanism)
- **Storage**: All analyses and outputs stored in Supabase Storage

## MeetingIntel Schema

Structured output format for extracted intelligence:

```json
{
  "decisions": [
    {
      "id": "string",
      "description": "string",
      "rationale": "string",
      "impact": "high|medium|low",
      "timestamp": "ISO date"
    }
  ],
  "tasks": [
    {
      "id": "string", 
      "title": "string",
      "description": "string",
      "assignee": "string",
      "due_date": "ISO date",
      "priority": "high|medium|low",
      "status": "pending|in_progress|completed"
    }
  ],
  "risks": [
    {
      "id": "string",
      "description": "string", 
      "severity": "high|medium|low",
      "mitigation": "string"
    }
  ],
  "insights": [
    {
      "id": "string",
      "description": "string",
      "category": "technical|business|user|process"
    }
  ],
  "next_actions": [
    {
      "id": "string",
      "action": "string",
      "owner": "string",
      "timeline": "string"
    }
  ]
}
```