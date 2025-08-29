# DxO Pilot Plan (MVP)

## Objectives
- Validate the end-to-end flow: import → AI alignment → Status/PRD diffs → commit.
- Measure real AI wallet consumption per document type and cadence.
- Prove time savings for technical lead and reduced “human context router” overhead.
- Collect qualitative feedback on UX and trust of AI-generated diffs.

## Scope (MVP)
- Web app (Next.js/React) + Supabase backend.
- GitHub App integration for file read/write to a selected repo.
- Status.md and PRD.md scaffolding + alignment wizard + highlights.
- "Paste anything" inputs: text, transcripts, PDFs (basic), markdown.
- Soft overage tolerance on AI usage to learn true cost.

## Timeline
- Week −2 to −1 (Now → end of August): Build MVP, instrument usage, seed docs.
- Week 0 (First week of September): Go-live in DxO pilot repository.
- Weeks 1–3: Iterate weekly on UX and accuracy; track metrics.
- Week 4: Pilot review and go/no-go on broader rollout.

## Success Criteria
- Time-to-update: ≤10 minutes from artifact to approved diff.
- Alignment edits: ≥60% of updates approved without manual edits by week 3.
- Highlight acknowledgments: ≥70% acknowledgment rate by week 3.
- Qualitative: pilot users report “fewer context questions” and “trust in diffs.”

## Stakeholders
- Pilot sponsor: Head of GenAI for Transformation at DxO Labs.
- Contributors: rotating designers, devs, PMs; 5–10 person squad.
- Decision cadence: weekly review; single threaded owner for go/no-go.

## Data & Privacy
- Use GitHub App with least-privilege scopes; no personal tokens stored.
- Store minimal artifacts in Supabase; prefer GitHub as source of truth.
- Redact sensitive data in logs; retain only necessary telemetry.

## Risks & Mitigations
- AI variability → human-in-the-loop diffs and rollbacks.
- Merge conflicts → pessimistic locking and small diffs.
- Cost spikes → wallet monitoring, soft throttles, optimization backlog.

## Metrics & Instrumentation
- Track: artifacts processed, wallet spend by artifact type, time-to-diff, approval rates, acknowledgments.
- Weekly pilot report: trends + qualitative feedback + backlog priorities.

