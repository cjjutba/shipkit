# Phase 05 — Module Backlog & Sequencing

**Owner:** Human (agents assist with enumeration)
**Time:** 2-4 hours
**Inputs:** `docs/prd.md`, `docs/user-stories.md`, gold standard from Phase 04
**Outputs:** `docs/backlog/` — one mini-spec per module, ordered

---

## Goal

Plan the build order for remaining modules. Order by dependency and risk. Write mini-specs that become Phase 06 inputs.

---

## Step 5.1: Enumerate Every Module

Spawn one explore agent with this prompt:

> Read `docs/prd.md`, `docs/user-stories.md`, `docs/data-model.md`. Enumerate every module needed for v1.
>
> A "module" = a coherent feature area that has its own pages, API endpoints, and data model. Examples: Auth, Settings, Projects, Tasks, Notifications.
>
> For each module, return:
> - Name
> - 1-sentence purpose
> - Key user stories it implements (cite story IDs)
> - Data model dependencies (which entities it touches)
> - Module dependencies (which modules must exist first)
> - Estimated complexity: S (1 day) / M (2-3 days) / L (4+ days)
>
> Return as a JSON array (for easy sequencing).

Review the list yourself. Cut anything not strictly v1. The agent will over-include — that's normal.

---

## Step 5.2: Sequence by Dependency and Risk

Order modules using these tiers:

### Tier 1: Foundation (build first)
Modules everything else depends on:
- Auth (signup, signin, password reset, email verification)
- Layout shell (navigation, header, footer)
- User settings (profile, account)
- Onboarding (if applicable)

### Tier 2: Core Entities (build in dependency order)
Your primary entities. Built parent-first (User → Workspace → Project → Task).

### Tier 3: Cross-Cutting (build after core)
Features that need data to be useful:
- Search
- Notifications
- Dashboard
- Reports / analytics
- Bulk operations

### Tier 4: Polish (build last)
- Empty-state illustrations and copy polish
- Onboarding flows that need real product context
- Help / docs in-app
- Keyboard shortcuts
- Animations (only if they add value)

---

## Step 5.3: Write Per-Module Mini-Specs

For each module in the backlog, create `docs/backlog/NN-<module-name>.md` (NN = build order).

Use this template:

```markdown
# Module: <Name>

**Build order:** NN
**Complexity:** S / M / L
**Estimated effort:** <X days>
**Tier:** Foundation / Core / Cross-cutting / Polish

## Purpose
<1-2 sentences>

## User stories implemented
- US-XX: <title>
- US-YY: <title>

## Pages / routes
- `/path/here` — purpose
- `/path/here/[id]` — purpose

## Data model
### Entities touched
- <Entity> — read / write / new

### Schema changes needed
- Add field X to Entity Y
- New entity Z with fields [list]
- Migration: `<timestamp>-<description>`

## API endpoints
- `GET /api/path` — purpose
- `POST /api/path` — purpose

## Edge cases to handle
1. <Edge case + expected behavior>
2. <Edge case + expected behavior>
3. <Edge case + expected behavior>

## Gold-standard patterns to apply
- `docs/reference/01-create-page.md` (create flow)
- `docs/reference/02-list-page.md` (listing)
- `docs/reference/04-mutations.md` (delete with confirmation)
- (etc.)

## Specific patterns NOT applicable
- <Pattern> — why N/A

## Permissions / RBAC
- Who can view: <roles>
- Who can create: <roles>
- Who can edit: <roles>
- Who can delete: <roles>

## Real-time considerations
- <If applicable: which events, which clients see them>

## Out of scope (v2+)
- <Feature not in v1>
- <Feature not in v1>

## Definition of Done
Standard module DoD (`checklists/module-dod.md`) PLUS:
- [ ] <Module-specific check>
- [ ] <Module-specific check>

## Risks
- <Risk + mitigation>
```

---

## Step 5.4: Sanity-Check the Backlog

Before declaring Phase 05 done:

- Total estimated effort < your time budget? If not, cut modules.
- Foundation modules are first? Otherwise dependencies will block.
- Any module that's M or L could potentially be split into two S/M? Consider it.
- Every module ties to user stories? Modules without stories shouldn't exist in v1.
- Anything got "tied" complexity that should escalate to L? Hidden complexity is the killer.

---

## The Discipline

- **You sequence, not agents.** Agents can enumerate, but ordering by risk/dependency is judgment work.
- **Cut aggressively.** Anything you're unsure about → cut. You can add in v2.
- **Mini-specs are SHORT.** 50-150 lines each. They're a brief, not a design doc.
- **Track real effort vs. estimate.** After each module in Phase 06, log actual time. Calibrate future estimates.

---

## Ready for Phase 06 when

- [ ] `docs/backlog/` has one file per module
- [ ] All modules sequenced (NN prefix)
- [ ] Foundation tier comes first
- [ ] Each spec has user stories, data, edge cases, DoD
- [ ] Total estimated effort fits the time budget
- [ ] No "TBD" or hand-waving in any mini-spec
- [ ] Backlog reviewed end-to-end by you

---

## Common Failures

| Failure | Symptom | Fix |
|---|---|---|
| Backlog too big | Won't ship in time budget | Cut to true v1 |
| Foundation deprioritized | Blocked Phase 06 progress | Reorder; build auth + shell first |
| Vague mini-specs | Phase 06 agents guess | Sharpen with concrete details |
| No edge cases listed | Modules ship without handling them | List 3+ per module |
| Missing data model deltas | Schema surprises mid-build | Spell out every change per module |

---

## Update `docs/STATE.md`

```markdown
Current phase: 06 — Per-Module Build Loop
Phase 05 completed: <date>
Total modules: <N>
First module to build: <name>
Next steps: see docs/phases/06-module-loop.md
```
