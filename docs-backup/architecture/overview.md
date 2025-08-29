## Architecture Overview

High-level system view and core flows for Synapse.

```mermaid
graph TB
  subgraph Client
    UI["Next.js/React + shadcn/ui"]
  end
  subgraph Vercel["Vercel (Serverless)"]
    API["API Routes /api/* (Node Serverless)"]
    WEBHOOKS["/api/github/webhook (Node Serverless)"]
  end
  subgraph Supabase
    AUTH["Auth (GitHub + Email Magic Link)"]
    DB[("Postgres + RLS")]
    STORAGE[("Storage: documents, analyses, outputs")]
    EDGE["Edge Functions (background jobs)"]
  end
  subgraph GitHub
    APP["Synapse GitHub App"]
    GHAPI["GitHub REST/GraphQL API"]
  end
  REDIS[("Upstash Redis (EU)")]
  AI["AI: AssemblyAI, Gemini 2.5 Pro, GPT‑5 thinking, Claude Sonnet 4 text_edit"]

  UI -->|Sign in| AUTH
  UI -->|Install App| APP
  APP -->|installation events| WEBHOOKS
  WEBHOOKS --> DB
  UI -->|repo list + actions| API
  API --> DB
  API <--> REDIS
  API -->|App JWT → Installation Token| GHAPI
  API --> EDGE
  UI -->|uploads| STORAGE
  EDGE --> AI
  EDGE --> STORAGE
  EDGE --> DB
  API -->|read/write contract.md| GHAPI
```

### Core Flows

```mermaid
sequenceDiagram
  autonumber
  participant U as User (GitHub or Email)
  participant UI as React UI
  participant A as Supabase Auth
  participant D as Supabase DB
  participant V as Vercel API
  participant G as GitHub App/API
  participant R as Redis

  U->>UI: Sign in
  UI->>A: GitHub or Magic Link
  A-->>UI: Session
  UI->>G: Install GitHub App (browser redirect)
  G-->>V: installation + repositories webhook
  V->>D: Upsert installation + repos
  UI->>V: Fetch repos for picker
  V->>D: Query repos
  V-->>UI: Repo list
  U->>UI: Select repo → create project
  UI->>V: Read/Write contract.md
  V->>R: Get or set installation token (TTL)
  V->>G: Create token if needed
  V->>G: REST: get/put file contents
  G-->>V: File content/commit
  V->>D: Audit event
```

```mermaid
sequenceDiagram
  autonumber
  participant U as User
  participant UI as React UI
  participant S as Supabase Storage
  participant E as Supabase Edge Fn
  participant A as AI Providers
  participant D as Supabase DB

  U->>UI: Upload audio/PDF/MD
  UI->>S: Direct upload (signed URL)
  UI->>E: enqueue processing(job URL)
  E->>A: AssemblyAI (if audio)
  E->>A: Gemini 2.5 Pro (analysis)
  E->>A: GPT‑5 thinking (reason)
  E->>A: Claude Sonnet 4 text_edit (write diff)
  A-->>E: Outputs
  E->>S: Save analyses/diffs
  E->>D: Persist alignment session & status
  UI->>D: Poll/subscribe status
```

### Regions
- Host all services in EU where possible (Vercel EU region, Supabase EU project, Upstash Redis EU).

### Serverless vs Edge
- GitHub webhooks + Octokit run on Node Serverless (crypto, Node libs).
- Long-running/compute work runs in Supabase Edge Functions; UI uploads directly to Supabase Storage.


