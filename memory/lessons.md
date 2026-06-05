# Shipkit Lessons

Append-only. Promote universal lessons here from per-project lessons.

## Format

```markdown
## YYYY-MM-DD — Phase / Area — Short Title

**Project:** <project name where learned>
**Phase:** <phase number / area>
**Context:** <what was the situation>
**Lesson:** <what was learned, in 2-3 sentences>
**Action taken:** <what we did about it>
**How to avoid in future:** <concrete steps for next project>
**Where this lives now:** <e.g., "added to CLAUDE.md template", "new docs/reference/X.md", "this lesson only">
```

---

## Seed Lessons (universal from prior CJ experience)

## 2026-01-01 — Phase 00 — Vision must be written by human alone

**Context:** Tempting to ask an agent to "help brainstorm" the vision. Always results in unscoped, generic ideas.
**Lesson:** Phase 00 is the one phase where agent involvement actively hurts. Agents broaden; phase 00 needs to narrow.
**Action taken:** Codified "no agents in Phase 00" in `docs/phases/00-validation.md`
**How to avoid in future:** Don't even open Claude Code until vision.md is written
**Where this lives now:** docs/phases/00-validation.md + docs/PRINCIPLES.md

---

## 2026-01-01 — Phase 04 — Skipping gold standard is the most expensive shortcut

**Context:** Tempting to jump from scaffold to building features. "I'll establish patterns as I go."
**Lesson:** Without a documented gold standard, every module gets built with agent guesses. By module 5, the codebase has 5 different patterns for the same thing. Refactoring takes longer than building gold standard would have.
**Action taken:** Phase 04 elevated to "highest-leverage phase" in Shipkit
**How to avoid in future:** Phase 04 is non-skippable. 2-3 days here saves 2-3 weeks later.
**Where this lives now:** docs/phases/04-gold-standard.md

---

## 2026-01-01 — Orchestration — Specialist Council > generalist review

**Context:** Used to spawn one "review my code" agent. Findings were shallow and inconsistent.
**Lesson:** A single agent reviewing for "everything" defaults to lint-level findings. Forced-specialty prompts (security ONLY / a11y ONLY) dig deeper because the agent can't satisfice with surface findings.
**Action taken:** Specialist Council is the default for all module reviews
**How to avoid in future:** Never spawn a generalist reviewer. Always 4-6 specialists in parallel.
**Where this lives now:** docs/ORCHESTRATION.md + prompts/review/specialist-council.md

---

## 2026-01-01 — Subagents — Output schema is non-negotiable

**Context:** Subagents returning prose. Synthesizing them across 5 agents was painful and inconsistent.
**Lesson:** When you specify exact output structure (sections, tables, fields), synthesis becomes mechanical. When you don't, every agent improvises and you can't merge results.
**Action taken:** Every prompt in `prompts/` specifies exact output schema
**How to avoid in future:** Never spawn an agent without specifying output shape
**Where this lives now:** prompts/README.md, every prompt template

---

## 2026-01-01 — Verification — "Build passes" claims are unreliable

**Context:** Agent reported "build passes" several times when it didn't. Found out later in CI.
**Lesson:** Subagents will report success if they "expect" success. They don't always actually run the command, or interpret partial output as success.
**Action taken:** Every execute prompt now requires pasting actual command output. Parent re-runs critical checks.
**How to avoid in future:** Verify, then trust. Never accept "passes" without output.
**Where this lives now:** All execute prompts + DoD checklist requires output paste

---

## 2026-01-01 — Git safety — `git add .` is the silent killer

**Context:** Subagents using `git add .` and accidentally staging unrelated files (other agents' work, generated files, IDE artifacts).
**Lesson:** In parallel sessions / multi-agent flows, `git add .` is catastrophic. It stages whatever's there, including other agents' work-in-progress.
**Action taken:** Hard ban in CLAUDE.md template
**How to avoid in future:** Stage specific files by path. Always.
**Where this lives now:** CLAUDE.md template + docs/PRINCIPLES.md

---

(End of seed lessons. Promote new universal lessons here from per-project `lessons-by-project/` files after each project.)
