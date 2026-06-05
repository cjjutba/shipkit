# Phase 01 — Specification

**Owner:** Human + agents (agents research and draft, human edits)
**Time:** 1 day
**Inputs:** `vision.md`
**Outputs:** `docs/prd.md`, `docs/user-stories.md`, `docs/data-model.md`

---

## Goal

Turn the vision into specs detailed enough that agents can plan implementation, but high-level enough that you're not designing code yet.

---

## Step 1.1: Draft the PRD

### Spawn parallel research agents (Pattern 1: Fan-out)

Use `prompts/plan/01-prd-research.md` as the base. Customize per project.

Spawn 3 agents in parallel:

**Agent A — Reference research:**
> "Research best-practice PRD structures for [project type]. Identify the 5-7 sections every good PRD has. Return a recommended outline tailored to [project type] with 1-2 sentence rationale per section."

**Agent B — Competitive landscape:**
> "Find 3 existing products in the [domain] space. For each: their core feature set, what they do well, what they do poorly, what makes ours different. Return a comparison table. Cite sources where possible."

**Agent C — Pitfall research:**
> "Identify the 5 most common failure modes when building [project type]. For each: the failure, why it happens, how successful products avoid it. Return as a ranked list with mitigations."

### Synthesize into `docs/prd.md`

You (CJ) are the editor. Use the agent outputs as raw material. Write the PRD yourself, in your voice.

Required sections:
- Product vision (from `vision.md`)
- Target user (persona, jobs-to-be-done, day-in-the-life if useful)
- Core user flows (detailed step-by-step from vision)
- Feature list with MVP / v2 / future labels
- Non-goals (the no-list from vision, expanded)
- Success metrics (how we know it's working)
- Constraints (tech, time, budget)
- Risks and mitigations

---

## Step 1.2: Write User Stories

For each core flow from the PRD, write 2-5 user stories.

Format:
> **Story:** As a [role], I want to [action], so that [outcome].
> **Acceptance:**
> - Given [precondition]
> - When [action]
> - Then [observable result]
> **Edge cases:** [list 2-3]

Aim for 10-30 stories total for MVP. More than 30 = scope is too big.

**Agent help:** Use `prompts/plan/01-user-stories-draft.md` to have an agent draft stories from your PRD. Then YOU edit. The agent gets you 70% there; the last 30% (your judgment about what matters) is yours.

---

## Step 1.3: Sketch the Data Model

**Critical:** This is sketching, not designing the schema. Save schema design for Phase 02.

For each entity:
- Name
- Purpose (one sentence)
- Key fields (just the ones that matter for design)
- Relations to other entities
- Lifecycle states (if any)

Format as a markdown doc, not code yet.

Example:
```markdown
## Project
- Purpose: A container for work owned by a User or Team
- Key fields: name, description, status, owner, createdAt
- Relations: belongsTo User (owner), hasMany Tasks, hasMany Members
- States: draft → active → archived
```

**Agent help:** Use `prompts/plan/01-data-model-sketch.md` to have an agent propose entities based on the PRD. Then YOU validate and adjust. Agents will overdo it — cut entities you don't need for v1.

---

## Step 1.4: Identify the Hard Problems

Before declaring spec done, ask: what are the 3-5 hardest parts of this project?

Examples:
- Real-time sync with conflict resolution
- Complex permission model
- External API integration with poor docs
- Performance with large data sets
- Multi-tenancy isolation

Document these in `docs/risks.md`. They get extra attention in Phase 02 (architecture) and Phase 04 (gold standard — pick a module that exercises at least one of these).

---

## The Discipline

- **You are the editor of the PRD.** Agents draft; you sign off. Every sentence in the PRD should sound like you wrote it.
- **No code yet.** Not even pseudocode. If you find yourself designing functions, you've drifted into Phase 02.
- **Don't let agents add features.** They will helpfully suggest "you might also want notifications, AI summaries, Slack integration..." Decline. Vision's no-list is the answer.
- **Time-box it.** One focused day. If you're still here in 3 days, you're over-engineering the spec.

---

## Ready for Phase 02 when

- [ ] `docs/prd.md` complete, edited by you, reads in your voice
- [ ] `docs/user-stories.md` has 10-30 stories with acceptance criteria
- [ ] `docs/data-model.md` has all v1 entities sketched
- [ ] `docs/risks.md` lists the top 3-5 hard problems
- [ ] You can explain the product to a friend in 60 seconds without notes
- [ ] Nothing in the spec violates the vision no-list

---

## Common Failures

| Failure | Symptom | Fix |
|---|---|---|
| Agents wrote the PRD | Reads like ChatGPT | Rewrite in your voice |
| Specs too detailed | Designing code in stories | Pull back to outcomes |
| Specs too vague | "User can manage projects" | Concrete acceptance criteria |
| Forgot edge cases | Only happy paths in stories | Add 2-3 edge cases per story |
| Entity sprawl | 15+ entities for an MVP | Cut to <10 |
| New scope crept in | PRD has features not in vision | Cut them back |

---

## Update `docs/STATE.md`

```markdown
Current phase: 02 — Stack & Architecture
Phase 01 completed: <date>
Next steps: see docs/phases/02-stack-and-architecture.md
```
