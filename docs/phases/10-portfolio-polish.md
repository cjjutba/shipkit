# Phase 10 — Portfolio Polish

**Owner:** Human + agents
**Time:** half-day to 1 day
**Inputs:** Phase 09 live + stable
**Outputs:** Portfolio-ready story (landing, case study, demos, public artifacts)

---

## Goal

Turn a shipped app into a presentation that gets you opportunities. **For portfolio work, the story is often more valuable than the code.**

CJ's positioning: **Product Engineer / Full-Stack / AI-Native. Idea to shipped product, in weeks not months. Ship fast without shipping fragile.**

Every Phase 10 artifact reinforces that positioning.

---

## Step 10.1 — Landing Page for the App

If the app itself doesn't have a clear marketing landing (most apps benefit from one), build it.

**Sections (standard):**
- Hero: value prop + CTA
- 3-5 feature highlights with visuals
- Live demo / try it now
- "Built with" tech stack (this signals to other engineers)
- About / by CJ (links to portfolio)

Use one execute agent with explicit copy direction. Don't let agents write the marketing copy alone — they default to bland. You edit every word.

---

## Step 10.2 — Case Study on Your Portfolio

This is the highest-leverage Phase 10 artifact for CJ's positioning.

A great case study covers:

### Hook (the 30-second version)
- One paragraph: the problem, the user, what shipped, in how long
- One headline metric ("Live in 17 days, 90+ Lighthouse, 8 modules")

### Problem
- Who has this problem
- Why existing solutions don't fit
- Why I built it (origin story if interesting)

### Approach
**This is the differentiator.** Most devs can't articulate their process. CJ can.
- Phase-by-phase summary (using Shipkit as the framework)
- Specific agent-orchestration decisions
- Where parallel agents accelerated work
- Where human gates caught issues agents missed
- Trade-offs made and why

### Technical Decisions
- Stack and why
- Architecture highlights
- 2-3 hard problems and how they were solved
- 1-2 "I'd do this differently" moments (honesty = credibility)

### Results
- Live demo link
- Screenshots / GIFs
- Lighthouse / metrics
- Time-to-ship vs. industry norm

### What I'd Do Differently
- 2-3 honest reflections
- Shows growth mindset

### Lessons
- 3-5 lessons captured (pull from `memory/lessons.md`)
- These signal "this engineer is constantly learning"

---

## Step 10.3 — Demo Material

### Screenshots
- Hero shot (homepage / primary screen)
- 3-5 feature shots (core flows)
- Mobile shot (if applicable)
- Optimized for web (compress, but not muddy)

### Loom / video walkthrough
- 3-5 minutes
- Script roughly: hook (10s) → problem (30s) → demo (3-4 min) → CTA (10s)
- Practice once before recording

### GIFs
- Key interaction GIFs for portfolio thumbnails
- Use a tool like Kap or CleanShot
- ≤3MB per GIF

---

## Step 10.4 — Public Artifacts

### GitHub repo
- README polished (screenshots, demo link, badges, run instructions)
- Pinned on profile
- Clean commit history (if proud of it)
- LICENSE file (MIT for portfolio defaults)

### Personal portfolio
- Project card with thumbnail, headline, link
- Case study link
- Live demo link
- Source code link (if public)

---

## Step 10.5 — Share the Story

This is where Shipkit becomes a competitive advantage.

### LinkedIn post
- The hook (what you built)
- The differentiator (HOW you built it — the process)
- A specific lesson (concrete, not generic)
- Link to case study and demo
- Visual (screenshot or GIF)

### Twitter / X thread
- 5-10 tweets
- First tweet: hook + visual
- Subsequent: process highlights, specific decisions, agent-orchestration patterns
- Last tweet: links + CTA

### Blog post (optional but high-leverage)
- "How I shipped [X] in [Y] weeks using AI agents"
- The Shipkit phases as section headers
- Specific examples from this project
- This kind of content is RARE and valuable in 2025-2026

### Submit
- Product Hunt if it's a real product
- Show HN if there's a technical angle
- Indie Hackers if it's a SaaS

---

## Step 10.6 — Update Shipkit Itself

After every project:

1. Snapshot project-specific lessons to `~/Projects/shipkit/memory/lessons-by-project/<project>.md`
2. Promote universal lessons to `~/Projects/shipkit/memory/lessons.md`
3. If you discovered new reusable patterns, add to `docs/reference/` in Shipkit
4. If you discovered new useful agent prompts, save to `prompts/`
5. Commit Shipkit. Tag (e.g., `v1.3.0`).
6. Note what changed in the Shipkit commit message

This is how Shipkit compounds. Project N+1 always beats project N.

---

## The Discipline

- **Case study > landing page > tweets.** Spend time in that order.
- **Honest > impressive.** "I'd do this differently" is more credible than "everything was perfect."
- **Process is the differentiator.** Most devs ship apps. Few can articulate HOW. That's CJ's edge.
- **Visuals matter.** A 5-second GIF beats a paragraph of description.
- **Always update Shipkit.** Don't let the lessons walk out the door.

---

## Ready to Call This Project DONE when

- [ ] App is live, stable, monitored
- [ ] Case study published on portfolio
- [ ] Demo video / GIFs created
- [ ] LinkedIn post published
- [ ] Twitter thread posted (if applicable)
- [ ] GitHub repo polished and pinned
- [ ] Shipkit updated with project's lessons
- [ ] You'd be comfortable showing this in a client pitch tomorrow

---

## Common Failures

| Failure | Symptom | Fix |
|---|---|---|
| Shipped but didn't market | App with no audience | Always do Phase 10 |
| Generic case study | Reads like every other portfolio | Be specific about process and trade-offs |
| Skipped video | Lower engagement on portfolio | Make a 3-min Loom — easy win |
| Didn't update Shipkit | Same lessons next project | Step 10.6 is non-optional |
| Took screenshots in dev mode | Looks unfinished | Screenshots from production |

---

## The Endgame

This is project N done. Tomorrow, Shipkit is sharper than yesterday. Next project starts smarter.

Update `docs/STATE.md`:

```markdown
Phase 10 completed: <date>
Status: SHIPPED
Live URL: <url>
Case study: <url>
Shipkit lessons promoted: <count>
```

Archive the project's `docs/STATE.md` summary into `~/Projects/shipkit/memory/lessons-by-project/<project>.md` so you can reference it for future projects.
