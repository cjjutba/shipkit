# START HERE

You (CJ or a Claude Code agent) are looking at a fresh Shipkit-based project. This file tells you exactly what to do, in what order.

---

## If You Are CJ (the human)

### First time using Shipkit on a project

1. Run the init script:
   ```bash
   ~/Projects/shipkit/scripts/init-project.sh <project-name>
   ```
2. `cd` into the new project. Open in Claude Code.
3. Open `docs/phases/00-validation.md`. Do the work in that file YOURSELF (no agents yet). Output: `vision.md`.
4. Move to `docs/phases/01-specification.md`. Now agents enter. Follow the file's instructions.
5. Continue phase by phase. Don't skip ahead. Each phase has a "Ready for Next Phase" gate.

### Returning to a project mid-flight

1. Open `docs/STATE.md` (created in Phase 03). It tells you which phase you're in and what's next.
2. Open the relevant `docs/phases/<NN>-*.md` file.
3. Continue.

### Per-project discipline rules

- **Never skip Phase 0.** Even for tiny apps. Scope discipline starts there.
- **Never skip Phase 4.** The gold-standard module is what makes Phase 6 fast and high-quality.
- **Never merge with red CI.** Ever.
- **Never let an agent decide scope.** Agents execute scope; you set it.

---

## If You Are Claude Code (the agent reading this on session start)

### Mandatory reading order

1. **`CLAUDE.md`** at project root — your constitution. Hard rules. Read all of it.
2. **`docs/STATE.md`** (if it exists) — current phase and next steps.
3. **`docs/PRINCIPLES.md`** — the disciplines that don't change.
4. **`docs/phases/<current-phase>.md`** — what to do right now.
5. **`docs/reference/`** (any relevant files for the work at hand).
6. **`memory/lessons.md`** — accumulated lessons. Skim. Apply.

### Rules of engagement

- Never start coding until you've read the above.
- Never modify files outside the current task's declared scope.
- Never run destructive git, never `git add .`, never `pnpm install` without explicit user instruction.
- Always cite file:line when making claims about the codebase.
- Always run the DoD checklist before declaring work complete.
- When in doubt, use the `ask_user` tool (clickable options preferred over yes/no in prose).

### What to do RIGHT NOW

Open `docs/STATE.md` and proceed from the phase listed there. If `docs/STATE.md` doesn't exist yet, this project is at Phase 00 — wait for the human.

---

## Quick Phase Index

| Phase | File | Owner | "Ready for next" gate |
|---|---|---|---|
| 00 Validation | `docs/phases/00-validation.md` | Human | `vision.md` exists, scope locked |
| 01 Spec | `docs/phases/01-specification.md` | Human + agents | PRD, user stories, data model sketched |
| 02 Stack | `docs/phases/02-stack-and-architecture.md` | Human + agents | `tech-stack.md`, `architecture.md` signed off |
| 03 Scaffold | `docs/phases/03-scaffold.md` | Agents | Repo builds, CI green, CLAUDE.md complete |
| 04 Gold Standard | `docs/phases/04-gold-standard.md` | Human-led | One module shipped at the highest bar, `docs/reference/` populated |
| 05 Backlog | `docs/phases/05-backlog.md` | Human | Ordered backlog with mini-specs |
| 06 Module Loop | `docs/phases/06-module-loop.md` | Agents | All modules pass DoD |
| 07 Hardening | `docs/phases/07-hardening.md` | Agents | All audits actioned |
| 08 Prod Readiness | `docs/phases/08-production-readiness.md` | Agents | Production-Readiness checklist green |
| 09 Deploy | `docs/phases/09-deploy-and-iterate.md` | Human + agents | Live on domain, monitored |
| 10 Polish | `docs/phases/10-portfolio-polish.md` | Human + agents | Case study published |

---

## The Mantra

> Plan in parallel. Build sequentially. Review specialist-style. Verify by hand. Ship with proof. Capture every lesson.
