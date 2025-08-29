# Synapse Pricing Strategy

## Pricing Model (v0.1 Update)

### Cloud Hosted: $399/Month (Single Plan)
- Up to 10 team members included.
- AI credit wallet: ~$290/month of usage included.
- Infrastructure allowance: ~$10/month (storage, bandwidth, routine compute).
- Margin target: ~$99/month gross margin (≈25%).
- All core features: GitHub integration, Status + PRD pipeline, alignment UI, highlights.

### Open Source (Self-Hosted)
- Free under OSI license; bring your own API keys.
- You pay your own AI and infra bills (likely higher than the $399 bundle at small scale).
- Community support; no guarantees.

### Notes On Usage
- The included AI wallet is a budgeting mechanism, not a hard cap.
- If internal costs persistently exceed the wallet, we will throttle heavy usage patterns or suggest plan upgrades.
- During pilot, soft overages are tolerated to learn real usage patterns.

### Future: Add-Ons (Post-MVP)
- Additional AI wallet packs for heavy users.
- Seats beyond 10 at $15–$20 per user.
- Annual plan at 10% discount.

## Pricing Rationale

### Current Tool Landscape For Technical Leaders
- Claude Pro: $20/month (with usage limits)
- ChatGPT Pro: $200/month
- Cursor: $20/month
- GitHub Copilot: $10/month
- Meeting transcription tool: $20/month
- Total: ~$270/month for individual tools without shared context.

### Synapse At $399/Month Provides
- Access to model mix (e.g., Gemini, OpenAI, Anthropic) via an included wallet.
- Generous processing within reasonable limits via the included AI wallet.
- Integrated workflow vs juggling multiple tools.
- Team collaboration vs individual subscriptions.
- Persistent project context vs isolated sessions.

### Value Creation Analysis

For a technical leader earning $150k/year ($75/hour):
- Current: 10 hours/week on context management ≈ $750/week cost.
- With Synapse: 5 hours saved/week ≈ $375/week value.
- Monthly value created: ~$1,500.
- ROI: ~3.7x on $399 investment.

### Competitive Pricing Snapshot

| Solution Type | Monthly Cost | What You Get |
|--------------|--------------|--------------|
| Meeting Tools | $50–100 (team of 5) | Just transcription |
| AI Assistants | $240 (individual) | No persistence |
| Synapse | $399 (team ≤10) | Integrated + hosted + wallet |
| Enterprise Tools | $500–2000 | Overkill for small teams |

## Pricing Psychology

### Why $399?
1. Single, simple plan: fewer decisions → faster conversion.
2. All-in positioning: upload anything without stressing metered costs.
3. Wallet framing: makes included value explicit and defensible.
4. Covers realistic small-team usage: reduces surprise overages.

### Why Not Pure Usage-Based?
1. Predictability: teams need budget certainty.
2. Encourages usage: no fear of running up bills.
3. Simplicity: one price, full access for most teams.
4. Value clarity: easy to calculate ROI.

## Pricing Evolution Strategy

### Phase 1: Launch (Current)
- $399/month flat rate.
- Focus on technical leaders.
- Validate value proposition and real usage costs.

### Phase 2: Growth (Month 3–6)
- Maintain $399 base.
- Add $15–$20/seat after 10 users.
- Introduce annual pricing (10% discount).

### Phase 3: Expansion (Month 6–12)
- Premium tier at $599 for larger teams (up to 15).
- Enterprise tier with custom pricing.
- API access tier for integrations.

### Phase 4: Market Maturity
- Specialized versions (Agency, Startup, Enterprise).
- Add-on modules (advanced analytics, custom AI models).
- Marketplace for extensions.

## Pricing Objection Handling

"It’s too expensive"
- Response: You’re already paying more for disconnected tools. We bundle AI usage via an included wallet, centralize context, and add team collaboration. If it saves just 4 hours a month, it pays for itself.

"We’re a small team"
- Response: Perfect—$399 covers up to 10 people. That’s ~$40/person for complete AI infrastructure—often less than one unproductive meeting.

"Can we try it first?"
- Response: Offer a 14-day free trial with full access. Most teams see value in week one when meeting notes automatically update project docs.

"What about enterprise pricing?"
- Response: For teams over 15 people, we offer custom pricing with SSO, SLA, and dedicated support.

## ROI Calculator

Time savings
- Context gathering: 5 hours/week saved.
- Meeting follow-ups: 2 hours/week saved.
- Documentation updates: 3 hours/week saved.
- Total: 10 hours/week × $75/hour = $750/week = ~$3,000/month value.

Efficiency gains
- Faster onboarding: new members productive 50% faster.
- Fewer clarification meetings: ~30% reduction in sync time.
- Better decisions: reduce rework from miscommunication.

Opportunity cost
- Without Synapse: technical leader is bottleneck.
- With Synapse: leader focuses on high-value work.
- Impact: 2x velocity on ambiguous projects.

## Pricing Testing Framework

Variables
- Price points: $349 vs $399 vs $449.
- Seat inclusion: 7 vs 10 vs 12.
- Trial length: 7 vs 14 days.
- Annual discount: 10% vs 15%.

Success metrics
- Trial → paid conversion rate.
- CAC and payback period.
- LTV by segment (founders vs agency pods).
- Churn rate by price point.

## International Pricing

Purchasing power parity
- Consider regional pricing after 6 months if adoption stalls in price-sensitive regions.
- Start with USD globally; add EUR/GBP by month 6 if needed.

Currency
- Price in USD initially; use Stripe for conversion.

## Open Source vs Cloud Hosted

Open Source
- Self-host with your own API keys and infra.
- Pros: control, flexibility, no vendor lock-in.
- Cons: higher true cost at small scale; operational burden.

Cloud Hosted ($399/month)
- Managed infra + included AI wallet + zero setup.
- Pros: predictable monthly cost; best experience; immediate updates.
- Cons: vendor-managed budget; limits aligned to wallet.

## Conclusion

The $399/month single plan positions Synapse as a premium yet predictable solution for small teams.
It bundles a realistic AI wallet, covers infra, and leaves sustainable margin while delivering integrated value beyond the sum of individual tools.
For teams that want control, the Open Source path is available—but Cloud Hosted will be cheaper and faster to value for most early adopters.

---

"One plan. One source of truth. AI included."

