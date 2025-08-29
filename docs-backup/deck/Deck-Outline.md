# Deck Outline

## 1. Cover
- Title: Synapse — AI-Powered Project Intelligence
- Subtitle: One plan. One source of truth. AI included.
- Visual: Logo + single hero line.

## 2. Problem
- Key message: Technical leads act as "human context routers" across scattered tools.
- Impact: Hours lost weekly; decisions and tasks fall through the cracks.
- Visual: Fragmented tool logos; arrows pointing at a person.

## 3. Who Feels It (ICP)
- Founders in EF/YC/Station F; squads of 5–10; agency pods.
- Tech leads juggling PM duties; no appetite for JIRA/Confluence overhead.
- Link: `docs/Ideal-Customer-Profile.md`.

## 4. Solution
- Synapse maintains a living Status + PRD as the single source of truth.
- Paste any artifact → AI alignment → human‑approved diff → commit.
- Visual: Flow from artifact → alignment → diff → GitHub.

## 5. Product (Screens)
- Status view with highlights; Alignment wizard; PRD anchors; Upload/paste modal.
- Visual: Screenshots or mockups from `mockups/`.
- Links: `docs/ui/status-rendering.md`, `docs/ui/prd-rendering.md`.

## 6. How It Works
- Web app (Next.js/React) + Supabase + GitHub App.
- AI pipeline: analysis → reasoning → writing; simplified for MVP.
- Links: `docs/ai/pipeline.md`, `docs/architecture/overview.md`.

## 7. Why Now
- Teams adopt AI, but tools lack memory; context debt grows.
- GitHub remains durable source of truth; we bridge the rest.

## 8. Market
- Beachhead: founders and 5–10 person squads; expand to agencies.
- TAM/SAM (narrative for now; add numbers when ready).

## 9. Competition & Positioning
- Alternatives: meeting tools, AI assistants, JIRA/Confluence.
- Our edge: single source of truth, GitHub-native, human‑approved diffs.
- Link: `docs/Business-Model/Competitive-Positioning.md`.

## 10. Business Model
- Single plan: $399/month, up to 10 seats.
- Includes ~$290 AI wallet + ~$10 infra; ~25% margin target.
- OSS self-host option.
- Link: `docs/Business-Model/Pricing-Strategy.md`.

## 11. Traction (Pilot)
- DxO pilot: timeline, goals, early metrics.
- Report weekly: time‑to‑diff, % auto‑approved, wallet spend by artifact.
- Link: `docs/Pilot/DxO-Pilot-Plan.md`.

## 12. Go-To-Market
- EF/YC/Station F cohort packs; founder‑led sales; case studies.
- Pricing for cohorts; referrals; activation metrics.
- Link: `docs/Strategy/Go-To-Market.md`.

## 13. Roadmap
- MVP (Sept): Web app + GitHub + alignment flow.
- iOS (Dec): read/ack + upload + approve.
- Android/Q1; Desktop if budget allows.
- Link: `docs/Strategy/Execution-Plan-and-Funding.md`.

## 14. Moat
- Accumulated structured context (Status/PRD + diffs) → better AI.
- Opinionated, machine‑friendly task format; high switching cost over time.

## 15. Security & Privacy
- GitHub App with least-privilege; minimal storage; RLS.
- Links: `docs/integrations/unified-auth.md`, `docs/data-model/rls-policies-v2.md`.

## 16. Metrics
- Activation: repo connected + first diff ≤48h.
- Value: time‑to‑diff ≤10m; ≥60% auto‑approvals by week 3.
- Retention: 4‑week ≥70%; referrals ≥15%.

## 17. Financial Plan
- Unit economics (v0.1): $399 plan; ~25% initial margin.
- Aim ≥60% margin by month 12 via optimization.
- Link: `docs/Strategy/Execution-Plan-and-Funding.md`.

## 18. Team
- Founder/CTO; FE contractor; fractional Design/PM; fractional DevOps.
- EF cofounder option (Aurélien) for GTM access.

## 19. Fundraise & Use of Funds
- Ask: pre-seed to execute pilot → cohorts → mobile.
- Use: team, AI/infrastructure, GTM experiments, security.
- Link: `docs/Strategy/Execution-Plan-and-Funding.md#use-of-funds`.

## 20. Appendix
- Demo flow; DxO case study; detailed architecture; pricing tests.

