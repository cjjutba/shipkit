# Build Prompts (Parent-Level Orchestration Guides)

This folder is for **parent-level** orchestration guides — not subagent prompts.

When the parent (you, or the main Claude Code session) is running the Phase 06 module loop, refer to these guides for step-by-step orchestration.

For actual subagent prompts, see:
- `prompts/plan/` — research/planning agents
- `prompts/execute/` — execute agents (build, scaffold)
- `prompts/review/` — review agents (Specialist Council)

---

## Module Loop Orchestration (Phase 06)

```
ORCHESTRATION CHECKLIST PER MODULE
==================================

[ ] Step 1 PLAN
    - In plan mode
    - Spawn 5 plan agents in parallel from prompts/plan/06-module-plan-fan-out.md
    - Wait for all
    - Synthesize into single module plan
    - submit_plan

[ ] Step 2 APPROVE
    - Human reviews submitted plan
    - Either approve, revise, or reject

[ ] Step 3 BUILD
    - Exit plan mode
    - Capture lessons from plan (if any) into memory/lessons.md FIRST
    - For S/M module: 1 execute agent from prompts/execute/06-module-build.md
    - For L module: Map-Reduce execute by layer with non-overlapping file scopes
    - Wait for completion
    - Verify build/lint/test claims by running them yourself

[ ] Step 4 REVIEW
    - Spawn 6 specialist agents in parallel from prompts/review/specialist-council.md
    - Wait for all
    - Synthesize verdicts into council summary

[ ] Step 5 FIX
    - Critical/High: fix inline OR spawn focused fix agent per category
    - Medium: fix inline if quick; else track in backlog
    - Low: track in backlog
    - Re-run failed specialists after fixes

[ ] Step 6 VERIFY (HUMAN ONLY)
    - Open app in browser/sim
    - Run through every flow (happy + edge cases)
    - Keyboard-only check
    - Mobile check
    - No agent can skip this step

[ ] Step 7 MERGE
    - Stage only this module's files (no git add .)
    - Commit with descriptive message
    - PR, CI green, squash-merge
    - Verify production deploy

[ ] Step 8 LESSON
    - Append non-obvious learnings to memory/lessons.md
    - Promote universal lessons to ~/Projects/shipkit/memory/lessons.md
```

---

## Hardening Orchestration (Phase 07)

```
PER AUDIT CATEGORY:
[ ] Spawn producer agent from prompts/plan/07-hardening-audit.md
[ ] Review findings, triage by severity
[ ] For Critical/High: spawn fix agents (Map-Reduce by file or by category)
[ ] For Medium: fix inline or backlog
[ ] For Low: backlog
[ ] Re-run producer to confirm fixes
```

---

## Anti-patterns to Avoid at the Orchestration Level

- Spawning agents one at a time when they could be parallel
- Skipping the Review step to "save time" (you'll pay later)
- Letting one execute agent modify files outside its declared scope
- Trusting agent claims of "build passes" without verifying
- Running the next module's loop before the current is fully merged + deployed
