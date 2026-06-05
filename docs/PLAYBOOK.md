# The Shipkit Playbook

The 30,000-foot view of the entire system. For the per-phase deep dives, see `docs/phases/`.

---

## The Mental Model

You are not a developer using AI. You are a **tech lead managing an AI engineering team**. Shipkit is the operating manual for that team.

- **You** own: vision, scope, architectural decisions, manual verification, deploy approval
- **Agents** own: research, writing code, running checks, drafting docs

Anywhere those lines blur, things break. Shipkit keeps the lines crisp.

---

## The 11 Phases (Compressed)

### Phase 00 — Validation & Scoping (Human only)
Lock the idea. Lock the scope. Write the explicit "no" list. **Deliverable:** `vision.md`.

### Phase 01 — Specification
Turn vision into PRD, user stories, data model sketch. Parallel research agents inform; human edits. **Deliverables:** `docs/prd.md`, `docs/user-stories.md`, `docs/data-model.md`.

### Phase 02 — Tech Stack & Architecture
Pick the stack deliberately. Design the architecture before code exists. **Deliverables:** `docs/tech-stack.md`, `docs/architecture.md`, `docs/nfr.md`.

### Phase 03 — Scaffold & Conventions
Bootstrap the repo. CI/CD live. CLAUDE.md complete. Hello-world deployed. **Deliverable:** Working green repo with preview + production environments.

### Phase 04 — Gold-Standard Reference Module
Build ONE module to the highest bar. Document every pattern. This becomes the reference for all subsequent modules. **Deliverables:** One shipped module + `docs/reference/` populated.

### Phase 05 — Module Backlog & Sequencing
Enumerate remaining modules. Order by dependency and risk. Write mini-specs. **Deliverable:** `docs/backlog/`.

### Phase 06 — Per-Module Build Loop
The workhorse phase. For each module: Plan → Approve → Build → Review → Fix → Verify → Merge → Lesson. **Deliverable:** All modules shipped to gold standard.

### Phase 07 — Cross-Cutting Hardening
Perf audit. A11y audit. Security audit. UX consistency pass. Copy pass. **Deliverable:** All audits actioned.

### Phase 08 — Production Readiness
Observability, backups, env hygiene, load handling. **Deliverable:** Production-Readiness checklist green.

### Phase 09 — Deployment & Observability
Custom domain, SSL, soft launch, iterate on real usage. **Deliverable:** Live, monitored, iterating.

### Phase 10 — Portfolio Polish
Landing page, case study, demo video, public artifacts. **Deliverable:** Portfolio-ready story.

---

## The Module Build Loop (Phase 06 internal)

This loop runs once per module. It IS the system.

```
1. PLAN     → spawn 3-6 parallel research agents → produce module plan → submit_plan
2. APPROVE  → human reviews plan, approves or revises
3. BUILD    → execute agent(s) implement following the plan
4. REVIEW   → 4-6 parallel specialist review agents catch issues
5. FIX      → resolve findings (inline or focused agent)
6. VERIFY   → human runs every flow by hand in the browser/app
7. MERGE    → stage scoped files only, PR, CI green, squash-merge, deploy
8. LESSON   → write any learnings to memory/lessons.md
```

Skip any step and quality drops. Run the full loop and every module ships at gold-standard quality.

---

## The Non-Negotiables (the principles that don't change)

1. **Scope is sacred.** The Phase 00 no-list is the answer to every "could we also..."
2. **Read before write.** Agents must read CLAUDE.md, the relevant gold standard, and current file before editing.
3. **Verify, then trust.** Agent says it works → run it. Always.
4. **DoD is mandatory.** No PR merges without all boxes checked.
5. **One decision at a time.** Never let agents make architectural calls in bulk.
6. **Parallel research, sequential execution.** Investigate in parallel; build in deliberate order.
7. **Capture every lesson.** `memory/lessons.md` is append-only. Future-you will thank present-you.
8. **Boring tech wins.** Don't innovate on stack; innovate on product.
9. **Human gates are non-negotiable.** Scope, manual verification, deploy approval — humans only.
10. **Specialist Council on every review.** Multiple focused review agents catch more than one generalist agent ever will.

---

## The Orchestration Patterns (used throughout)

See `docs/ORCHESTRATION.md` for full details. Quick reference:

| Pattern | When |
|---|---|
| Fan-out / Fan-in | Parallel independent research (default for Plan phase) |
| Pipeline | When each step truly depends on the previous |
| Map-Reduce | Same operation across many files/modules |
| Scatter-Gather-Decide | Research → human decides → execute |
| Specialist Council | Multiple expert reviews of the same artifact (default for Review phase) |
| Producer-Consumer | One agent finds work, others execute it |
| Tournament | High-stakes work, multiple attempts, pick best |

---

## How Shipkit Stays Fresh

After each project:

1. Snapshot project-specific lessons → `~/Projects/shipkit/memory/lessons-by-project/<project>.md`
2. Promote universally-applicable lessons → `~/Projects/shipkit/memory/lessons.md`
3. If you discovered a new reusable pattern, add it to `docs/reference/` in Shipkit (not just the project)
4. If you discovered a new useful agent prompt, save it to `prompts/`
5. Commit Shipkit. Tag with version (e.g., `v1.3.0`).

Shipkit compounds. Project N+1 is always better than project N.
