# Ideal Customer Profile (ICP)

## Overview
Synapse targets small, cross-functional teams where **AI-mediated collaboration** prevents coordination breakdowns between designers, developers, and PMs.
The platform eliminates the "human context router" role by helping different roles understand each other's constraints through intelligent document collaboration.

## Anchor Persona
**Technical Leader as Cross-Role Coordinator**
- CTO/Tech Lead managing designer ↔ developer ↔ PM collaboration
- Example: Head of GenAI coordinating rotating teams across design, product, and engineering
- **Core Pain**: Spending 10+ hours/week translating constraints between roles instead of building
- **AI-Mediated Solution**: Platform helps each role understand others' limitations automatically

## Primary Segments
- Founders in incubators and accelerators: Entrepreneur First, YC, Station F, and similar ecosystems.
- Small product squads (5–10 people) without a dedicated scrum manager.
- Technical founders and senior ICs acting as PM by necessity.
- Agency and studio pods delivering prototypes for multiple clients in parallel.

## Top Pains
- Too many surfaces to keep in sync (docs, tickets, slides, chat, recordings).
- “Human context router” tax: retelling decisions and status across teams and tools.
- Process friction: resistance to JIRA/Confluence overhead for early-stage work.
- AI tools that don’t retain project memory or converge to a single source of truth.

## Jobs To Be Done
- Capture decisions, tasks, risks, and requirements from any artifact (meeting, PDF, slide, MD).
- Keep a living Status + PRD as the single source of truth.
- Mediate between roles (designer, dev, PM, founder) via AI alignment prompts and diffs.
- Make context accessible to downstream AI agents with minimal setup.

## Why Now
- Explosion of AI tools without persistent context creates decision and alignment debt.
- Early teams prioritize shipping speed and avoid heavyweight process.
- GitHub remains the durable source of truth for technical work; AI can bridge the rest.

## Alternatives Today
- JIRA + Confluence + ad‑hoc docs and slides.
- Chat-first project updates (Slack/Discord) with low retention and discoverability.
- Individual AI assistants (Claude/ChatGPT/Cursor) without shared, persistent memory.

## Decision Criteria
- Low setup and low ceremony; works with existing repos and files.
- Trust and control: human‑in‑the‑loop review of AI changes.
- Clear diff and audit trail; easy to share with stakeholders and investors.
- Reasonable, predictable cost at small team scale.

## Adoption Path (MVP → v0.1)
- Week 0: Connect GitHub repo, scaffold `status.md` + `PRD.md`.
- Week 1: Import a few meetings/docs; approve AI diffs in minutes instead of hours.
- Week 2–3: Share read-only status/PRD links with investors and partners.
- Week 4: Rely on ICP-friendly integrations (Slack notifications, Google Docs/PDF import).

## Product Implications for v0.1
- Keep the pipeline simple: prioritize a single‑model or two‑step flow plus a direct edit mode.
- Make GitHub optional for viewers; allow email or magic-link collaborators to read/ack.
- Optimize for “paste anything” inputs and fast alignment.
- Zero-config templates for Status and PRD; strict, machine-friendly task format.

## Pricing Signals
- Bundle base usage for a small team (5–10 people) at a predictable monthly price.
- Avoid per-seat gatekeeping early; consider usage tiers if costs spike.
- Investor‑friendly: exportable, shareable docs with minimal vendor lock‑in.

## Key Metrics
- Time from artifact → approved update.
- % of updates auto‑approved without edits after 2 weeks.
- Team acknowledgment rate on highlights.
- “Where is X?” question volume trend in Slack/DMs.

