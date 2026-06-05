# Phase 00 — Validation & Scoping

**Owner:** CJ (human only — no agents)
**Time:** 2-4 hours
**Output:** `vision.md` at project root

---

## Why This Phase Exists

Agents are excellent at execution and mediocre at scoping. If you let agents help here, they will help you build something unbounded. Phase 00 is YOUR job — it sets the constraints that make every subsequent phase efficient.

Skipping Phase 00 is the #1 cause of failed agent-driven projects.

---

## The Six Questions

Answer each of these in `vision.md`. Be ruthless. Short answers > long answers.

### 1. The one-sentence pitch
> "A [type of app] for [user] that does [core value] differently because [unique angle]."

If you can't write this sentence cleanly, you're not ready for Phase 01.

### 2. The minimum viable scope
What's the absolute smallest version that delivers the core value?

For portfolio / MVP work: if you can't build it in 2-3 weeks of focused effort, cut more.

### 3. The 3-5 core user flows
Not features. Flows. End-to-end journeys a user takes.

Example: "User signs up → creates a workspace → invites a teammate → both see real-time updates."

If you have more than 5 flows for v1, your scope is too big.

### 4. The explicit no-list
Everything the product is NOT in v1. This list is sacred. It's the answer to every "could we also...".

Examples:
- No mobile native apps (web responsive only)
- No SSO (email/password only)
- No team billing (single-user only)
- No public API
- No advanced search (basic filtering only)

### 5. The user
Who is this for? Specifically. The more concrete the user, the better the product decisions.

Bad: "Small business owners."
Good: "Solo accountants in Belgium handling 20-50 SMB clients, currently using Excel + email."

### 6. The definition of "done"
What does success look like? Be specific and measurable.

Example: "Live on a domain. 5 core flows working. Lighthouse score >90. CI/CD green. README with screenshots. Deployed cost <$20/mo."

---

## The `vision.md` Template

Create `vision.md` at the project root with this structure:

```markdown
# <Project Name> — Vision

## Pitch
<One sentence>

## The User
<Concrete persona, jobs-to-be-done>

## Why This Exists
<2-3 sentences. The problem. The angle.>

## Core Flows (v1)
1. <Flow 1>
2. <Flow 2>
3. <Flow 3>
4. <Flow 4> (optional)
5. <Flow 5> (optional)

## Minimum Scope (v1)
<Bulleted list of what's IN v1>

## The No-List (NOT in v1)
- <Explicit no>
- <Explicit no>
- <Explicit no>
- (etc.)

## Definition of Done
- [ ] <Concrete success criterion>
- [ ] <Concrete success criterion>
- [ ] <Concrete success criterion>

## Constraints
- Time budget: <weeks>
- Cost budget: <$/mo for hosting>
- Tech preferences: <if any — usually defer to stack presets>
- Audience: <portfolio | client | internal>

## Risks (top 3)
1. <Risk and mitigation>
2. <Risk and mitigation>
3. <Risk and mitigation>
```

---

## The Discipline

- **Do this alone.** No agents. No "help me brainstorm." You're locking the foundation.
- **Time-box it.** Half a day max. If you're stuck longer, you don't have a clear enough idea — go think more, not write more.
- **Be willing to walk away.** If after Phase 00 the idea doesn't feel exciting or feasible, kill it. You just saved yourself 3 weeks.

---

## Ready for Phase 01 when

- [ ] `vision.md` exists at project root
- [ ] You can recite the one-sentence pitch from memory
- [ ] The no-list has at least 5 items
- [ ] You'd be comfortable showing this to a client / employer
- [ ] You still want to build this after writing it down

---

## Common Failures

| Failure | Symptom | Fix |
|---|---|---|
| Pitch is vague | "An app for productivity" | Narrow the user; narrow the value |
| Too many flows | 8+ core flows | Cut to 5; rest go to v2 |
| No no-list | "We'll figure it out" | Force at least 5 explicit nos |
| Vague DoD | "It should be good" | Measurable criteria only |
| Solving everything | Trying to compete with mature products | Pick one wedge; do it excellently |

---

## Next: Phase 01 — Specification

When Phase 00 is locked, create `docs/STATE.md` with:

```markdown
# Project State

Current phase: 01 — Specification
Started: <date>
Vision locked: <date>

Next steps: see docs/phases/01-specification.md
```

Then open `docs/phases/01-specification.md`.
