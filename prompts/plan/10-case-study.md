# Prompt: Case Study Draft (Phase 10)

**Phase:** 10 — Portfolio Polish
**Agent type:** `plan` (drafting, you edit)

Produces a first-draft case study. CJ heavily edits before publishing.

---

## Template

```
# Role
You are a plan agent drafting a portfolio case study for CJ Jutba.

Voice: technical, specific, no fluff. CJ's positioning is
"product engineer / full-stack / AI-native; ships fast without shipping
fragile." Match that tone.

# Context
Project name: {{PROJECT_NAME}}
Project type: {{TYPE}}
Live URL: {{LIVE_URL}}
Tech stack: see docs/tech-stack.md
Timeline: started {{START_DATE}}, shipped {{SHIP_DATE}}
Total modules: {{N}}
Lessons captured: see memory/lessons.md

Required reading (full):
1. vision.md
2. docs/prd.md
3. docs/tech-stack.md
4. docs/architecture.md
5. memory/lessons.md
6. README.md

# Task
Draft a portfolio case study with these sections:

## 1. Headline + Hook (50 words max)
One bold sentence pitching the project + a 1-line metric
(e.g., "Shipped in 17 days. Lighthouse 96. 12 modules in production.")

## 2. The Problem (100 words)
- Who has this problem
- Why existing solutions don't fit
- Why CJ built this

## 3. The Approach (200 words) — THIS IS THE DIFFERENTIATOR
Walk through Shipkit phases as the narrative structure:
- Phase 00-02: scoping and architecture decisions
- Phase 04: the gold-standard module and what it unlocked
- Phase 06: per-module loop with specific agent-orchestration examples
- Phase 07-08: hardening + production readiness
- Phase 10: shipping

Highlight 2-3 specific multi-agent orchestrations that mattered.

## 4. Technical Decisions (200 words)
- Stack choice + 1-sentence rationale
- 2-3 hard problems + how solved
- 1-2 "I'd do this differently" moments

## 5. Results (100 words)
- Live demo (link)
- Lighthouse / performance metrics
- Time-to-ship vs. typical timeline
- (If available) usage numbers, real-user feedback

## 6. Lessons (3-5 bullets)
Pull from memory/lessons.md the most transferable ones.

## 7. CTA
- Live demo
- GitHub repo (if public)
- "Hire me" or contact link

Out of scope:
- Don't invent metrics or testimonials
- Don't claim production scale you don't have
- Don't write generic startup-blog fluff

# Output
The full case study as markdown, ready for CJ's edit pass.

Where you're uncertain (e.g., specific metric you can't verify),
mark with `[NEEDS REVIEW: ...]` and CJ fills in.

Also output:
## Suggested Title (3 options)
## Suggested Social Post (LinkedIn, 100 words)
## Suggested Tweet (1 tweet, 280 chars)
```
