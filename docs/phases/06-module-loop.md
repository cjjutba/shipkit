# Phase 06 — Per-Module Build Loop

**Owner:** Agents orchestrated by human
**Time:** Per backlog; this phase consumes 60-70% of total project time
**Inputs:** `docs/backlog/`, gold standard from Phase 04
**Outputs:** All modules shipped to gold-standard quality

---

## Goal

Systematically build each module using a repeatable, high-quality 8-step loop. The loop IS the system.

---

## The Loop (per module)

```
1. PLAN     → parallel research → produce module plan
2. APPROVE  → human reviews plan
3. BUILD    → execute agent(s) implement
4. REVIEW   → Specialist Council
5. FIX      → resolve findings
6. VERIFY   → human runs every flow by hand
7. MERGE    → PR, CI green, squash-merge, deploy
8. LESSON   → capture learnings
```

Run this loop **per module**, in backlog order. Don't parallelize modules across loops — finish one before starting the next.

---

## Step 1 — PLAN (parallel research)

Open the module's backlog file. Enter plan mode.

Spawn 4-5 parallel agents using `prompts/plan/06-module-plan-fan-out.md`:

**Agent A — File-by-file plan:**
> Read `docs/backlog/NN-<module>.md` and the gold-standard reference module. List every file we'll need to create or modify for this module. Group by layer (frontend pages, frontend components, frontend hooks/services, backend controllers/services/DTOs, schema). For each: purpose, gold-standard pattern reference.

**Agent B — Data model & migrations:**
> Read the module spec + `prisma/schema.prisma` (or equivalent). Draft the schema additions/changes needed. Include the migration name and idempotent SQL where required. Identify any breaking changes.

**Agent C — API contract:**
> Read the module spec + existing API conventions in CLAUDE.md. Specify every endpoint: method, path, request shape (DTO), response shape, status codes, auth requirements, permissions. Return as a contract.

**Agent D — Edge cases & failure modes:**
> Read the module spec. List 10+ things that could go wrong: empty states, error states, concurrent edits, network failures, permission denials, validation failures, race conditions. For each: expected behavior.

**Agent E — Test plan:**
> Based on the spec + gold-standard test patterns (`docs/reference/09-tests.md`), list the tests this module needs: unit, integration, e2e. Include the critical user flow e2e tests.

Synthesize into a single module plan. Use `submit_plan`. The plan should include:
- File list (create/modify) with purpose each
- Schema changes + migration name
- API contract
- Edge cases + behavior
- Test list
- Step-by-step build order (which file first, which last)
- Lesson capture stub at end

---

## Step 2 — APPROVE

Read the plan critically. Ask:

- All patterns aligned with gold standard?
- Missing files or layers?
- Edge cases comprehensive?
- Anything sneaking in beyond spec scope?
- Migration safe (idempotent for index/constraint ops)?
- Test coverage matches DoD?

Approve, revise, or reject.

---

## Step 3 — BUILD

### For Small modules (<10 files)
One execute agent. Use `prompts/execute/06-module-build.md` as template.

### For Medium modules (10-25 files)
One execute agent with a precise file list and explicit step order.

### For Large modules (25+ files)
**Map-Reduce (Pattern 3)** — split by layer with non-overlapping file scopes:
- Agent 1: backend (schema, controller, service, DTOs)
- Agent 2: frontend pages
- Agent 3: frontend components, hooks, services

Critical: layers must be sequenced so the contract holds. Usually: backend contract first (or scaffolded), then frontend can build against it.

### Required in every execute agent prompt
- Reference to CLAUDE.md
- Reference to gold standard module (exact path)
- Reference to specific `docs/reference/NN-*.md` files
- Explicit DoD checklist (paste from `checklists/module-dod.md`)
- Explicit out-of-scope list
- Required reading list
- Verification commands to run before completion

---

## Step 4 — REVIEW (Specialist Council, Pattern 5)

Spawn 4-6 review agents in parallel using `prompts/review/specialist-council.md`. Customize per module:

1. **Pattern compliance** — "Diff against gold standard, list deviations"
2. **Type safety** — "Find `any`, unsafe casts, missing null checks"
3. **Error handling** — "Verify every async op has error handling and UI states"
4. **Accessibility** — "Keyboard, focus, labels, contrast audit"
5. **Security** — "Auth checks per endpoint, input validation, IDOR, injection surfaces"
6. **Build/lint integrity** — "Run build + lint + typecheck, report all"

Each returns a findings report with severity (Critical / High / Medium / Low) and specific file:line.

---

## Step 5 — FIX

Bucket the findings:
- **Critical / High:** Must fix before merge. Inline or one focused agent per category.
- **Medium:** Fix inline if quick; otherwise add to backlog as follow-up issue (don't block merge).
- **Low:** Decide case-by-case. Usually defer to backlog.

Don't ship a module with known Critical or High unresolved. **This discipline separates portfolio-quality from agent-soup.**

Re-run the failed specialists after fixes to confirm resolution.

---

## Step 6 — VERIFY (human only)

Open the app in a browser/simulator. Run through every flow this module touches:

### Happy path checklist
- [ ] Does the feature work end-to-end?
- [ ] Are success states clear?

### Empty state
- [ ] What does a brand-new user see?
- [ ] Empty state copy is helpful and on-brand?

### Error state
- [ ] Kill your network. What happens?
- [ ] Submit invalid data. What happens?
- [ ] Trigger a 500. What happens?

### Edge cases
- [ ] Very long strings
- [ ] Special characters
- [ ] Unicode / emoji
- [ ] Rapid clicks (double-submit prevention)
- [ ] Slow connection (loading states)

### Mobile / responsive
- [ ] Works at 375px wide?
- [ ] Touch targets ≥44px?

### Accessibility
- [ ] Keyboard-only navigation through the whole flow
- [ ] Screen reader reads it sensibly (basic check)
- [ ] Focus visible on every interactive element
- [ ] Focus traps correctly in modals

**Agents cannot do this step.** You are the final gate.

---

## Step 7 — MERGE

- Stage ONLY this module's files (`git add path/to/file path/to/file`)
- Commit: `feat(<module>): <short summary>` (or `fix:`, etc.)
- Include in body: short why, list of files, DoD checklist completed
- Push, open PR
- Wait for CI green
- Verify preview environment looks right
- Squash-merge to main
- Verify production deploy succeeded
- Verify the feature works in production

---

## Step 8 — LESSON

If anything non-obvious happened during this module, append to `memory/lessons.md`:

```markdown
## YYYY-MM-DD — <Module>: <Short title>

**Context:** [What was the situation]
**Lesson:** [What was learned]
**Action taken:** [What we did]
**How to avoid in future:** [Concrete: update CLAUDE.md? add to gold standard? add a check?]
```

Universal lessons → also append to `~/Projects/shipkit/memory/lessons.md` so future projects inherit.

---

## Pacing

- **Small module:** Loop completes in 2-4 hours
- **Medium module:** Loop completes in 0.5-1 day
- **Large module:** Loop completes in 1.5-3 days

If a loop is dragging beyond these, something's wrong:
- Spec was incomplete → fix spec, restart from Step 1
- Gold standard had a gap → fix gold standard doc, then continue
- Agent confused → tighten prompts, restart Step 3

**Don't power through a confused loop.** Stop, diagnose, fix the system, then resume.

---

## When to Skip Steps (almost never)

| Step | Skippable? | When |
|---|---|---|
| 1 Plan | Never. Even tiny modules. |
| 2 Approve | Never. |
| 3 Build | Never. |
| 4 Review | Rarely. Only for genuinely trivial modules with <5 files. |
| 5 Fix | Only if Review found nothing. |
| 6 Verify | NEVER. This is the human gate. |
| 7 Merge | Never. |
| 8 Lesson | Only if nothing non-obvious happened. |

---

## The Discipline

- **Run the full loop.** Skipping = quality drops.
- **Don't batch modules.** Finish one fully before starting the next.
- **Trust the gold standard.** If gold standard says X, do X. Don't argue mid-module.
- **Update the gold standard if needed.** If you discover the pattern is wrong, update `docs/reference/`, then continue. Don't fork patterns.
- **Verification is sacred.** Skipping Step 6 = future bugs you'll have to fix in production.

---

## Ready for Phase 07 when

- [ ] Every backlog module has completed the full loop
- [ ] Every module is live in production
- [ ] `memory/lessons.md` has been updated as you went
- [ ] No "TODO: fix later" in code (or all tracked as backlog issues)
- [ ] All CI green on main
- [ ] You've manually verified every core flow in production

---

## Common Failures

| Failure | Symptom | Fix |
|---|---|---|
| Skipped Plan step | Modules built incoherently | Always start with parallel research |
| Skipped Review step | Bugs ship to prod | Run Specialist Council every time |
| Skipped Verify step | Users find your bugs | Manually verify every module |
| Batched modules | Compounding incoherence | Finish one, learn, then next |
| Patterns drifted | Module N looks different from N-1 | Re-anchor to gold standard |
| Lessons not captured | Repeating mistakes | Add Step 8 to every loop |

---

## Update `docs/STATE.md`

After each module:
```markdown
Phase 06 module <NN-name> shipped: <date>
Modules remaining: <list>
```

When all modules done:
```markdown
Current phase: 07 — Cross-Cutting Hardening
Phase 06 completed: <date>
Modules shipped: <N>
Next steps: see docs/phases/07-hardening.md
```
