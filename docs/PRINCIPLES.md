# Shipkit Principles

The disciplines that do not change per project. Every agent and every CJ-decision is bound by these.

---

## 1. You Are the Tech Lead

Agents execute. Humans decide scope, architecture, and what "done" means. The moment you start asking an agent "what should I build?" — you've lost the chair.

**Rule:** Every architectural decision, scope decision, and "is it good enough" decision is made by CJ or escalated to CJ. Agents propose; humans dispose.

---

## 2. Scope Discipline > Speed

Scope creep destroys more projects than slow execution does. Shipkit's Phase 00 explicit no-list is the answer to every "could we also...".

**Rule:** If a request isn't in the current phase's scope, it goes to the backlog. No exceptions, even from yourself.

---

## 3. Plan in Parallel, Build Sequentially

Investigation parallelizes beautifully. Execution does not. Use parallel agents for research, plans, reviews. Use serial discipline for code that lands on main.

**Rule:** Default to parallel research (3-6 agents) for any non-trivial planning. Default to one focused execute agent (or one carefully-partitioned map-reduce) for builds.

---

## 4. Read Before Write

The #1 cause of bad agent edits is editing without reading. CLAUDE.md, gold-standard reference, and the actual file being modified — all read before any change.

**Rule:** Every agent prompt that includes write actions must require reading CLAUDE.md + relevant gold standard first. Verify in the output that the agent referenced what it read.

---

## 5. Verify, Then Trust

Agents are confidently wrong all the time. The build doesn't actually pass. The test wasn't actually run. The pattern wasn't actually followed.

**Rule:** Every agent claim is suspect until proven. Build claim → run build. Test claim → run tests. Pattern claim → diff against reference.

---

## 6. The DoD Is Sacred

Definition of Done is not a wishlist. It's the merge gate.

**Rule:** No PR merges with unchecked DoD boxes. If a box can't be checked, fix it OR explicitly defer (with an issue tracked) OR explicitly drop it (with rationale).

---

## 7. The Gold Standard Is the North Star

One module, built to the highest bar, with every pattern documented. Every subsequent module pattern-matches against it. Quality propagates by reference, not by hope.

**Rule:** No module starts without the agent reading the gold-standard reference. Reviews compare against it.

---

## 8. Specialist Council on Every Review

One generalist reviewer misses things specialists wouldn't. Four specialists in parallel catch nearly everything.

**Rule:** Default review = 4-6 specialist agents (pattern compliance, type safety, error handling, a11y, security, build). Run on every module merge.

---

## 9. Capture Every Lesson

Every surprise, every workaround, every "I won't make that mistake again" — write it down. Compounding wisdom is how project N+1 beats project N.

**Rule:** Every phase ends with a lesson-capture step. Append to `memory/lessons.md`. Promote universal lessons to Shipkit.

---

## 10. Boring Tech Wins

Innovate on product, not on stack. Familiar tech ships faster, fails less, and is easier for future-you (or the next engineer) to maintain.

**Rule:** Stack choices default to Shipkit's stack presets unless a project has a genuine reason to deviate. "It looks cool" is not a reason.

---

## 11. Human Gates Are Non-Negotiable

Three places agents cannot stand in for humans:

1. **Scope decisions** (Phase 00, ongoing)
2. **Manual verification** (Phase 06 Step 6, every module)
3. **Production deploy approval** (Phase 09)

**Rule:** Agents can prep, draft, suggest. They cannot execute these three without explicit human approval each time.

---

## 12. Boring Process > Heroic Recovery

Following the playbook even when you're "sure" you can skip a step is what makes Shipkit work. Heroics in production are a symptom of process failure earlier.

**Rule:** When tempted to skip a phase or step, write down why. If the reason is "I'm in a rush," do it anyway. If the reason is structural (the step genuinely doesn't apply), update Shipkit so future-you doesn't ask again.

---

## 13. One Decision at a Time

Agents will happily make 50 micro-decisions in a single response, each plausible, collectively incoherent.

**Rule:** Break work into single-decision steps. Each step: decide, implement, verify, move on. Never let an agent batch architectural decisions.

---

## 14. Default to Asking

When ambiguity is material (could change the outcome, the scope, or the risk), ask. Use the `ask_user` tool with clickable options. Don't guess.

**Rule:** Agents err toward asking when the choice has real consequences. Default-decide only when consequences are minor or reversible.

---

## 15. Failure Is Information

When something breaks, the goal is the root cause, not the workaround. Workarounds become tomorrow's surprises.

**Rule:** Every failure gets a root-cause analysis (even brief) before a fix lands. The RCA goes into the lesson capture if it's non-obvious.

---

## The Anti-Patterns (the stuff that quietly ruins projects)

| Anti-pattern | Symptom | Fix |
|---|---|---|
| "Agents will figure it out" | Incoherent codebase, conflicting patterns | Tech-lead mode. Decide explicitly. |
| "Just one more feature" | Scope creep, never ships | Phase 00 no-list. Hold the line. |
| "I'll add tests later" | No tests, ever | Tests in gold standard from Phase 04. |
| "It works on my machine" | Bugs only in prod | CI/CD from Phase 03. Preview envs. |
| "Looks good to me" | Bugs found by users | Manual verification, Phase 06 Step 6. |
| "I'll fix it later" | Tech debt avalanche | Don't merge with known issues. |
| "Let me try a different stack" | Mid-build rewrite | Lock stack in Phase 02. Do not revisit. |
| "This is good enough" | Mediocre portfolio | Phases 07 and 10 are not optional. |
| "I trust the agent" | Production bugs from hallucinated code | Verify, then trust. Always. |
| "I'll skip the gold standard" | Every module fights the same battles | Phase 04 is the highest-leverage phase. Don't. |

---

## The Mantra

> **Plan in parallel. Build sequentially. Review specialist-style. Verify by hand. Ship with proof. Capture every lesson.**
