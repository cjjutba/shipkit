# Phase 04 — Gold-Standard Reference Module

**Owner:** Human-led, agents assist (this is the most hands-on phase)
**Time:** 2-3 days
**Inputs:** Phase 03 outputs, `docs/prd.md`
**Outputs:** One fully-shipped module + `docs/reference/` populated

---

## Why This Phase Is the Highest-Leverage Phase in Shipkit

Every subsequent module is built by pointing agents at this one and saying "do that, but for X."

Quality propagates by reference. Without a gold standard, every module is built from scratch with agent guesses, and the codebase becomes incoherent. With a gold standard, agents build coherent quality at speed.

**Spend the time here. It pays back 10x.**

---

## Step 4.1: Pick the Module

Pick a module that:
- Exercises every common pattern (CRUD, forms, lists, detail views, validation, optimistic updates, error states, loading states)
- Is genuinely useful (not throwaway)
- Isn't trivial (a "User profile" page is too simple)
- Isn't highest-risk (don't pick "Payments" for v1)
- Touches at least one of the hard problems from `docs/risks.md`

**Default pick for most apps:** The primary entity CRUD module. "Tasks", "Projects", "Documents", "Posts", etc.

---

## Step 4.2: Build It Hand-Held (this phase is NOT a fan-out)

Resist the urge to spawn 5 parallel agents. Build this module **deliberately, step-by-step**, making every pattern decision consciously.

For each step:
1. **Decide the pattern** (with agent research if helpful)
2. **Implement it** (agent does the typing; you review every line)
3. **Document the pattern** in `docs/reference/`
4. **Verify it works end-to-end**

### The 10 Pattern Decisions to Make

Work through these in order. Each becomes a doc in `docs/reference/`.

1. **`01-create-page.md`** — Create/new entity flow
   - Routing, form structure, validation, submit UX, redirect on success, error display
2. **`02-list-page.md`** — List view
   - Data fetching, pagination/infinite scroll, filtering, sorting, search, skeleton, empty state, error state, row actions
3. **`03-forms.md`** — Form patterns
   - Form library, validation strategy (Zod schemas), field components, error states, async validation, dirty/submitting states
4. **`04-mutations.md`** — Create/update/delete + optimistic UI
   - Mutation hooks, optimistic updates, rollback on error, cache invalidation, success/error toasts, button spinner states
5. **`05-error-handling.md`** — Errors at every layer
   - API errors, validation errors, network errors, unexpected errors, error boundaries, user-facing copy
6. **`06-states.md`** — Loading / empty / error / skeleton states
   - Where each is used, components, copy guidelines, accessibility for live updates
7. **`07-rbac.md`** — Permissions (skip if no RBAC)
   - Where checks live (route guard, component, API), fallback UI, permission denied UX
8. **`08-realtime.md`** — Real-time sync (skip if N/A)
   - WebSocket/SSE setup, event shape, cross-portal sync, optimistic + real-time reconciliation
9. **`09-tests.md`** — Tests at every layer
   - Unit (utils, hooks), integration (API + DB), e2e (critical flows), test file naming, test conventions
10. **`10-accessibility.md`** — A11y patterns
    - Keyboard nav, ARIA roles, focus management (esp. modals), screen reader testing, color contrast

For each doc:
- **Title + 1-sentence purpose**
- **The pattern** (1-2 paragraphs)
- **The canonical code snippet** (copy from your reference module)
- **Why this pattern over alternatives** (brief rationale)
- **When to deviate** (rare; explicit conditions)
- **Link to reference file** (`path/to/file.ts:Lx-Ly`)

---

## Step 4.3: Use the Reference Doc Template

Every reference doc follows the same shape. See `docs/reference/_TEMPLATE.md` for the template.

---

## Step 4.4: Update CLAUDE.md

Once the gold standard is done:

1. In CLAUDE.md, replace `<<REFERENCE_MODULE_NAME>>` with the actual module name
2. Fill in the Gold Standard table with the actual `docs/reference/NN-*.md` filenames
3. Add a "Quick Pattern Lookup" section so agents can find the right reference fast:

```markdown
## Quick Pattern Lookup

| When building | Read |
|---|---|
| A new "create" page | 01-create-page.md |
| A new list/index page | 02-list-page.md |
| Any form | 03-forms.md |
| Any mutation | 04-mutations.md |
| Anything async | 05-error-handling.md + 06-states.md |
| RBAC checks | 07-rbac.md |
| Anything live-updating | 08-realtime.md |
| Adding tests | 09-tests.md |
| Anything user-facing | 10-accessibility.md |
```

---

## Step 4.5: Verify the Gold Standard

Run the full **Specialist Council** (Pattern 5) on the module BEFORE proceeding to Phase 05. This catches gaps in the gold standard itself.

Spawn 6 review agents in parallel using `prompts/review/specialist-council.md` (adapted for the module).

Each specialist reviews and reports gaps. You fix gaps in BOTH the module and the corresponding `docs/reference/` doc.

This is the only time in the project you'll Specialist-Council your own work. Subsequent modules use the gold standard as their reference; the gold standard has nothing to compare against except your judgment.

---

## The Discipline

- **Hands-on.** This is the one phase where you should not be fan-outing 5 agents. Build deliberately.
- **Document as you go.** Don't "build now, document later." The doc IS the deliverable.
- **Test as you go.** Every pattern includes its test pattern. If you can't write a clean test, the pattern is wrong.
- **Adopt zero shortcuts.** Every shortcut here is a shortcut in 20 future modules.

---

## Ready for Phase 05 when

- [ ] One module fully working end-to-end
- [ ] All 10 reference docs written (or explicit "N/A — reason")
- [ ] Module passes full DoD checklist (`checklists/module-dod.md`)
- [ ] Specialist Council review completed, gaps addressed
- [ ] CLAUDE.md updated to point at the gold standard
- [ ] Build / lint / typecheck / tests all green in CI
- [ ] Module deployed to production
- [ ] You'd be comfortable showing this to a senior engineer

---

## Common Failures

| Failure | Symptom | Fix |
|---|---|---|
| Picked too simple a module | Patterns don't cover real cases | Pick something exercising CRUD + forms + state |
| Built fast, documented later | Reference docs are bare | Document AS you build |
| Skipped tests | Pattern lacks test pattern | Add tests now, before Phase 05 |
| Skipped a11y | A11y debt across all modules | Bake in from this module |
| Didn't run Specialist Council | Gaps propagate | Run it before Phase 05 |
| One pattern feels forced | Wrong pattern picked | Iterate the pattern, not just the code |

---

## Update `docs/STATE.md`

```markdown
Current phase: 05 — Module Backlog & Sequencing
Phase 04 completed: <date>
Gold standard module: <name>
Reference docs: docs/reference/01..10.md
Next steps: see docs/phases/05-backlog.md
```
