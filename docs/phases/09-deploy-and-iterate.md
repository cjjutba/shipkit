# Phase 09 — Deployment & Observability

**Owner:** Human + agents
**Time:** 1-2 days (then ongoing)
**Inputs:** Phase 08 production-readiness green
**Outputs:** Live on custom domain, monitored, iterating on real usage

---

## Goal

Ship it. Watch it. Fix what surfaces.

---

## Step 9.1 — Domain & SSL

- Buy/configure custom domain (Namecheap, Cloudflare, etc.)
- Point DNS to hosting provider (CNAME / A record)
- Verify SSL provisioned (most providers automatic)
- Set up `www` and apex domain (redirect one to the other)
- Update env vars / config to use the custom domain
- Update README, CLAUDE.md, and any public docs with the new URL

### CDN/edge config (if applicable)

- Cache static assets aggressively
- Cache API endpoints with appropriate `Cache-Control`
- Image optimization (next/image, Cloudinary, etc.)
- Geographic routing (if global audience)

---

## Step 9.2 — Pre-Launch Smoke Test

Before sharing with anyone, run a manual smoke test on the production URL:

- [ ] Homepage loads <2s
- [ ] Signup works end-to-end (use a real test account)
- [ ] Login works
- [ ] Every core flow works (from `docs/prd.md`)
- [ ] No console errors in browser
- [ ] No errors in Sentry from the test session
- [ ] Mobile (real device, not just dev tools)
- [ ] Forgot password works (real email arrives)
- [ ] Logout works

If ANY of these fail, do not soft-launch. Fix first.

---

## Step 9.3 — Soft Launch

- Share with 3-5 friends/peers for first real feedback
- Ask for: "Try to do [core flow]. Tell me where you got stuck."
- Watch Sentry for errors
- Watch analytics for behavior (drop-off points)
- Note every confusing moment they hit

### Don't go wide yet
Wait 24-48 hours after soft launch. Real users will find issues you and agents missed. Fix the top issues before broader sharing.

---

## Step 9.4 — Iterate on Real Usage

Real users surface things you can't predict. Fix the high-impact ones:

| Signal | Action |
|---|---|
| Same UX confusion mentioned by 2+ users | Fix the UX, not the user |
| Sentry error spiking | Root-cause + fix |
| Drop-off at specific step | Smooth that step |
| Performance complaint | Profile + fix |
| Feature request | Add to backlog (don't build immediately) |

Run the **module loop** (Phase 06) for any non-trivial fixes. Don't shortcut quality just because you're "post-launch."

---

## Step 9.5 — Public Launch

When you're confident:

- Post on LinkedIn / Twitter / your channels
- Add to portfolio (Phase 10)
- Submit to Product Hunt / Hacker News if relevant
- Watch metrics for the surge

---

## Ongoing: The Production Discipline

Once live, recurring responsibilities:

### Daily (first 2 weeks post-launch)
- Check Sentry for new errors (10 min)
- Check analytics for anomalies (5 min)
- Check uptime monitor (instant)

### Weekly
- Triage any backlog issues that accumulated
- Review user feedback / requests
- Plan next iteration

### Monthly
- Review dependency updates (security patches)
- Review hosting costs
- Review backups working

### Per major change
- Run the module loop
- Test in staging before prod
- Watch closely post-deploy

---

## The Discipline

- **Don't go wide too fast.** Soft launch surfaces 80% of real issues for 5% of the risk.
- **Watch the signals.** Sentry and analytics are noisy at first. Pay attention. Patterns emerge.
- **Fix root causes.** Workarounds in production become tomorrow's surprises.
- **Maintain the playbook.** Production fires are usually preventable. Update CLAUDE.md / `docs/reference/` / Shipkit when you find a gap.

---

## Ready for Phase 10 when

- [ ] Live on custom domain
- [ ] SSL working
- [ ] Soft launch completed
- [ ] Top 3 post-launch issues fixed
- [ ] Stable for 48+ hours (no Sentry spikes, no uptime issues)
- [ ] At least 5 real users have used it
- [ ] You're confident enough to put it on your portfolio

---

## Common Failures

| Failure | Symptom | Fix |
|---|---|---|
| Skipped smoke test | Embarrassing launch bugs | Manual smoke test, every time |
| Went wide immediately | Outages, embarrassment | Soft launch first |
| Ignored Sentry | Errors accumulate | Daily check first 2 weeks |
| Fixed via hot-patches | No tests, no review | Run the loop even post-launch |
| Stopped maintaining playbook | Same issues recur next project | Update Shipkit |

---

## Update `docs/STATE.md`

```markdown
Current phase: 10 — Portfolio Polish
Phase 09 completed: <date>
Live URL: <url>
Soft launch: <date>
Issues fixed post-launch: <count>
Next steps: see docs/phases/10-portfolio-polish.md
```
