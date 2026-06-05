# Multi-Agent Orchestration Reference

Quick-reference guide for the patterns used throughout Shipkit phases. For pattern selection by phase, see `docs/phases/`.

---

## The Fundamental Constraint

**Subagents cannot communicate with each other.** All coordination happens at the parent (orchestrator) level. The parent is the conductor; subagents are musicians who can't hear each other.

Every pattern below is a way for the parent to compose subagent work.

---

## Pattern 1: Fan-Out / Fan-In

Spawn N independent agents simultaneously, wait for all, synthesize.

**Use for:** Research across independent areas, plan-mode investigation, gathering inputs for a decision.

**Structure:**
```
Turn 1: spawn A, B, C in ONE assistant turn (parallel)
[wait for all]
Turn 2: synthesize results
```

**Rules:**
- All agents spawned in a single tool-call block (true parallelism)
- Non-overlapping scopes (no two agents investigating the same files)
- Identical output schema (so synthesis is mechanical)
- 3-6 agents max — beyond that, returns diminish

---

## Pattern 2: Pipeline

Output of agent N becomes input to agent N+1.

**Use for:** Phases with hard dependencies (research → design → implement).

**Structure:**
```
Turn 1: spawn A
Turn 2: read A, DISTILL, spawn B with distilled context
Turn 3: read B, DISTILL, spawn C with distilled context
```

**Rules:**
- Always distill before passing forward (don't dump A's full output into B's prompt)
- Validate each handoff (subtle errors compound)
- Slow — only use when dependencies require it

---

## Pattern 3: Map-Reduce

Split work into N chunks, process each in parallel with identical agent template, merge.

**Use for:** Auditing every file, per-module operations, refactoring patterns across many files.

**Structure:**
```
1. Parent enumerates chunks
2. Spawn N agents with templated prompt, one per chunk
3. Merge mechanically into unified output
```

**Rules:**
- Output schema is mandatory (merge depends on it)
- 3-8 chunks usually optimal
- No cross-chunk dependencies

---

## Pattern 4: Scatter-Gather-Decide

Parallel research → human decision → execute.

**Use for:** Architectural decisions, scope decisions, anywhere ambiguity is material.

**Structure:**
```
Scatter:  3-5 explore/plan agents in parallel
Gather:   parent synthesizes
Decide:   parent OR ask_user (often the latter for ambiguous decisions)
Execute:  single execute agent (or further fan-out)
```

**Rules:**
- Decision is explicit (use `ask_user` with clickable options when material)
- Don't let scatter agents make the decision — they have shallow context

---

## Pattern 5: Specialist Council

Multiple agents review the SAME artifact from DIFFERENT specialty perspectives.

**Use for:** Code review, plan review, architectural review.

**Default Specialist Council for Shipkit module reviews:**
1. **Pattern compliance** — diff against gold standard
2. **Type safety** — `any`, unsafe casts, null checks
3. **Error handling** — async error handling, loading/error UI states
4. **Accessibility** — keyboard nav, screen reader, focus, contrast
5. **Security** — auth, input validation, IDOR, injection surfaces
6. **Build/lint integrity** — build runs clean, lint clean, type-check clean

**Rules:**
- Each specialist's prompt forces focus on their specialty ONLY
- Spawn all in one parent turn (parallel)
- Parent resolves conflicts between specialists
- Consensus findings are highest-confidence; conflicts need parent (or human) decision

---

## Pattern 6: Producer-Consumer

One agent finds the work; multiple agents execute it.

**Use for:** "Find all instances of X, then fix them," cross-cutting hardening work.

**Structure:**
```
Turn 1: spawn Producer ("find all X, return as structured list")
Turn 2: parent batches list into chunks
Turn 3: spawn N Consumer agents, each owning a chunk (Map-Reduce)
Turn 4: merge
```

**Rules:**
- Producer accuracy is critical — consider running twice with different framings
- Consumer scope must be bounded (give them their exact slice, not the full list)
- Topologically order if items have dependencies

---

## Pattern 7: Hierarchical (subagents spawn subagents)

**Default position: avoid.** Token costs explode, debuggability craters. Use only when encapsulating a complex reusable workflow.

---

## Pattern 8: Tournament / Voting

Spawn N agents to attempt the same task. Pick the best result.

**Use for:** High-stakes one-shot work, when output quality varies a lot.

**Rules:**
- Vary prompts slightly to get genuine diversity
- Define "best" criteria upfront
- Expensive — justify the spend

---

## Pattern Selection by Shipkit Phase

| Phase | Primary patterns |
|---|---|
| 00 Validation | None (human only) |
| 01 Spec | Fan-out (research) + Pipeline (PRD → user stories → data model) |
| 02 Stack | Fan-out (option research) + Scatter-Gather-Decide (final pick) |
| 03 Scaffold | Single execute agent (linear, well-defined) |
| 04 Gold Standard | Fan-out research → Pipeline build (one step at a time, hand-held) |
| 05 Backlog | Fan-out (enumerate modules from spec) + human sequencing |
| 06 Module Loop | Fan-out (Plan) → Single execute (Build) → Specialist Council (Review) |
| 07 Hardening | Producer-Consumer (find issues, then fix) + Map-Reduce by category |
| 08 Prod Readiness | Specialist Council (each readiness category as a specialist) |
| 09 Deploy | Pipeline (deploy → verify → monitor → iterate) |
| 10 Polish | Fan-out (case study research, landing copy options) |

---

## Orchestration Disciplines

### 1. The parent is the ONLY shared state
All cross-agent info flows through the parent's context. Minimize what needs to flow.

### 2. Specify the merge strategy BEFORE spawning
If you can't crisply describe how you'll combine N agent outputs, you're not ready to spawn them.

### 3. Idempotency and isolation in parallel execute
Two parallel execute agents must NEVER modify the same files. Partition cleanly or run sequentially.

### 4. Failure isolation
Design so one agent failing doesn't invalidate the whole orchestration.

### 5. Verify at every join point
Whenever you gather subagent outputs, be skeptical. Did each return the schema? Did each actually do the work? Are there contradictions?

### 6. Cost awareness
A 5-agent fan-out can easily burn 100k+ tokens. Worth it for high-leverage work; wasteful for things doable in 2 inline tool calls.

---

## Anti-Patterns

| Anti-pattern | Why it's bad | Fix |
|---|---|---|
| "Parallel" agents in separate turns | Not actually parallel | Single tool-call block |
| Overlapping scopes | Wasted tokens, conflicting outputs | Crisp boundaries in each prompt |
| Identical prompts expecting diversity | You get the same answer N times | Differentiate prompts |
| Subagent makes orchestration decisions | Shallow context, bad decisions | Parent decides; agents execute |
| One subagent doing one thing | Overhead for no parallelism gain | Just do it inline |
| Re-spawning for small fixes | Full agent cost for a one-liner | Fix inline |
| Trusting subagent reports unverified | Hallucinations, half-work | Verify at every join |
