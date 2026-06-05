# Phase 07 — Cross-Cutting Hardening

**Owner:** Agents (CJ verifies findings and prioritizes fixes)
**Time:** 2-3 days
**Inputs:** All Phase 06 modules shipped
**Outputs:** All cross-cutting audits actioned

---

## Goal

Address concerns that span the whole app, not any single module. Perf, a11y, security, UX consistency, copy.

This phase is what separates a portfolio app from a hobby project.

---

## The 6 Audit Categories

Run as **Producer-Consumer (Pattern 6)** per category: one agent finds issues, then fan-out fixers handle them.

### 7.1 Performance Audit

**Producer agents (parallel):**
- "Audit bundle size. Run [build with analyzer]. Identify largest dependencies. Suggest code-splitting opportunities. Return ranked by potential KB savings."
- "Audit DB queries. Find N+1s, missing indexes, queries >100ms in dev. Return as a list with severity."
- "Audit React renders (or [framework equivalent]). Find components re-rendering unnecessarily. Identify missing memoization where it matters. Return prioritized."
- "Run Lighthouse on every main route. List every score under 90 with specific remediation. Include LCP, CLS, INP details."

**Fix:** Prioritize by impact/effort. Most-impact-least-effort first. Don't optimize past your NFR targets.

### 7.2 Accessibility Audit

**Producer agents (parallel):**
- "Audit keyboard navigation across the app. List every flow where keyboard-only navigation fails or feels broken. Cite specific routes/components."
- "Audit screen reader experience. Run through main flows with VoiceOver/NVDA. List labels missing, announcements wrong, landmarks missing."
- "Audit color contrast across all routes. Find ratios below 4.5:1 (text) or 3:1 (UI). Return as list with current/target."
- "Audit focus management. Especially modals, dialogs, dropdowns. Find focus traps missing, focus restoration missing, focus invisible."
- "Audit ARIA usage. Find incorrect roles, redundant ARIA, missing required attributes."

**Fix:** A11y bugs are user bugs. Treat as Critical/High.

### 7.3 Security Audit

**Producer agents (parallel):**
- "Attempt auth bypass. Can protected endpoints be hit without a valid session? Try every endpoint. Report any that respond."
- "Attempt IDOR. Can User A access User B's resources by changing IDs? Try every parameterized endpoint."
- "Audit input validation. For every POST/PUT/PATCH endpoint, try: malformed JSON, missing required fields, wrong types, oversized payloads, null bytes, very long strings. Report any 500s or unexpected behavior."
- "Check rate limiting. Is there rate limiting? Where? Test with rapid requests. Report missing."
- "Audit secrets. grep the repo for accidentally-committed keys, tokens, .env files. Report any."
- "Run dependency vulnerability scan. Report critical/high CVEs in dependencies."
- "Audit auth token storage. localStorage vs httpOnly cookie? CSRF protection?"

**Fix:** Security issues are Critical by default. Triage carefully but don't delay fixes.

### 7.4 Error Handling Audit

**Producer agent:**
- "Audit error handling across the app. Find every async operation, verify it has try/catch or error boundary. Find every UI that fetches data, verify it has a loading state and error state. Find error messages exposed to users — they should be user-friendly, not stack traces. Return prioritized findings."

**Fix:** User-facing errors should always be friendly. Internal logs should always be detailed.

### 7.5 UX Consistency Pass

**Producer agents (parallel):**
- "Audit loading states. Are skeletons used consistently? Spinners? Where does each appear?"
- "Audit empty states. Every list view should have an empty state. List any missing."
- "Audit error states. Every fetcher should have an error state. List any missing."
- "Audit toasts/notifications. Are success/error toasts used consistently for mutations?"
- "Audit typography, spacing, color. Find inconsistencies (different button styles for same action, different spacing between sections, different headings sizes)."
- "Audit modal/dialog consistency. Same patterns for confirms, forms, info?"

**Fix:** Consistency is a hallmark of polish. Pull odd-ones-out toward the dominant pattern.

### 7.6 Copy & Content Pass

**Producer agent:**
- "Audit every user-facing string. Find: 'Lorem ipsum', 'TODO', '[placeholder]', empty alts, generic 'Error occurred', vague button labels ('Submit' instead of 'Create Project'). Find inconsistent voice (formal vs casual). List every issue with location."

**Fix:** This is where amateur apps reveal themselves. Spend real time here. Microcopy that helps the user (placeholder text, helper text, tooltips, empty state guidance) is a portfolio differentiator.

---

## The Process Per Category

For each category:

1. Spawn the producer agent(s) in parallel
2. Review findings as a human — triage Critical/High/Medium/Low
3. For Critical/High: spawn fix agents (one per logical batch) using Map-Reduce
4. For Medium: fix inline or defer to backlog with tracked issues
5. For Low: decide case-by-case
6. Re-run the producer to confirm fixes

---

## The Discipline

- **Triage by impact, not by ease.** The temptation is to fix easy ones first. Resist — fix high-impact ones first.
- **Don't fix everything.** Diminishing returns. Stop when NFR targets are met and user-facing issues are resolved.
- **Track deferrals.** Anything not fixed gets a backlog issue. "Fix later" without tracking = never.
- **Capture lessons.** Patterns you missed in Phase 04 / Phase 06 are gold-standard updates. Push the lessons UP into Shipkit if universal.

---

## Ready for Phase 08 when

- [ ] All 6 audit categories completed
- [ ] All Critical/High findings resolved
- [ ] Medium findings either fixed or tracked
- [ ] NFR targets from `docs/nfr.md` met
- [ ] Lighthouse ≥90 on every main route
- [ ] Manual keyboard-only walkthrough succeeds for every core flow
- [ ] No "TODO" / "Lorem ipsum" / debug logs in production code
- [ ] `memory/lessons.md` updated with what you learned

---

## Common Failures

| Failure | Symptom | Fix |
|---|---|---|
| Skipped this phase | Looks unpolished | This phase is non-optional |
| Fixed easy ones, skipped hard ones | NFR misses, a11y debt | Triage by impact |
| Didn't re-run audits after fixes | Regressions undetected | Verify fixes |
| Found gold-standard gaps but didn't update | Future modules will repeat | Update `docs/reference/` |

---

## Update `docs/STATE.md`

```markdown
Current phase: 08 — Production Readiness
Phase 07 completed: <date>
Audits run: perf, a11y, security, error handling, UX, copy
Lighthouse scores: <list>
Next steps: see docs/phases/08-production-readiness.md
```
