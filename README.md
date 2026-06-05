# Shipkit

**Owner:** CJ Jutba — Product Engineer / Full-Stack / AI-Native
**Tagline:** Idea to shipped product, in weeks not months. Ship fast without shipping fragile.

Shipkit is CJ's reusable, end-to-end playbook for building production-ready apps with Claude Code (and any other agentic coding tool). It encodes the entire workflow — from idea validation to portfolio polish — as a copy-pasteable system you drop into every new project.

---

## What Shipkit Is

A **system**, not a framework. It contains:

- A **CLAUDE.md template** that becomes your agent constitution per project
- **11 phase playbooks** covering the entire build lifecycle (00 Validation → 10 Polish)
- A library of **reusable subagent prompts** for plan/build/review/execute work
- **Gold-standard reference doc templates** so every module is built to the same bar
- **Definition of Done checklists** so nothing ships half-baked
- A **memory/lessons system** so every project makes the next one faster and better
- **Stack presets** for the four work types CJ ships: web, mobile, SaaS, internal tools
- An **init script** to bootstrap a fresh project from this template in one command

---

## When to Use Shipkit

| Project type | Use Shipkit? |
|---|---|
| Hobby / portfolio project | Yes — slim it down, but the discipline still applies |
| Client MVP | Yes — this is the primary use case |
| Founder/startup work | Yes — Shipkit IS the "weeks not months" pace |
| Enterprise project | Yes — the playbook scales up with phase rigor |
| Internal tool | Yes — use the internal-tools stack preset |
| Tiny one-off script | No — overkill, just write it |

---

## How to Use Shipkit

### Option A: Bootstrap a new project (recommended)

```bash
cd ~/Projects
~/Projects/shipkit/scripts/init-project.sh my-new-app
cd my-new-app
# Open in Claude Code, start at docs/phases/00-validation.md
```

### Option B: Copy artifacts into an existing project

```bash
cp -r ~/Projects/shipkit/templates/claude-md/CLAUDE.md ./CLAUDE.md
cp -r ~/Projects/shipkit/docs ./docs
cp -r ~/Projects/shipkit/prompts ./prompts
cp -r ~/Projects/shipkit/checklists ./checklists
cp -r ~/Projects/shipkit/memory ./memory
# Edit CLAUDE.md to fill in project-specific values
```

### Option C: Just read it as a reference

The whole repo is designed to be readable. Browse `docs/phases/` for the full lifecycle.

---

## Where to Start

**ALWAYS START HERE:** `docs/START_HERE.md`

It walks you through which phases to do, in what order, and what to hand to Claude Code at each step.

---

## The 11 Phases

| # | Phase | Owner | Output |
|---|---|---|---|
| 00 | Validation & Scoping | Human (CJ) | `vision.md`, scope locked |
| 01 | Specification | Human + agents | PRD, user stories, data model sketch |
| 02 | Tech Stack & Architecture | Human + agents | Stack chosen, architecture doc |
| 03 | Scaffold & Conventions | Agents | Working repo, CI/CD live, CLAUDE.md done |
| 04 | Gold-Standard Reference Module | Human-led + agents | One module at the highest bar + reference docs |
| 05 | Module Backlog & Sequencing | Human | Ordered module list with mini-specs |
| 06 | Per-Module Build Loop | Agents (orchestrated) | Each module shipped to gold standard |
| 07 | Cross-Cutting Hardening | Agents | Perf, a11y, security, UX consistency passes |
| 08 | Production Readiness | Agents | Observability, backups, env hygiene |
| 09 | Deployment & Observability | Human + agents | Live on domain, monitored, iterated |
| 10 | Portfolio Polish | Human + agents | Case study, demos, public artifacts |

---

## The Repo Map

```
shipkit/
├── README.md                          # this file
├── docs/
│   ├── START_HERE.md                  # the entry point — read first
│   ├── PLAYBOOK.md                    # high-level overview of the whole system
│   ├── PRINCIPLES.md                  # the disciplines that don't change per project
│   ├── ORCHESTRATION.md               # multi-agent patterns reference
│   ├── phases/                        # one file per phase, deeply detailed
│   │   ├── 00-validation.md
│   │   ├── 01-specification.md
│   │   ├── 02-stack-and-architecture.md
│   │   ├── 03-scaffold.md
│   │   ├── 04-gold-standard.md
│   │   ├── 05-backlog.md
│   │   ├── 06-module-loop.md
│   │   ├── 07-hardening.md
│   │   ├── 08-production-readiness.md
│   │   ├── 09-deploy-and-iterate.md
│   │   └── 10-portfolio-polish.md
│   ├── reference/                     # gold-standard pattern doc templates
│   │   └── _TEMPLATE.md
│   └── stacks/                        # stack preset docs per work type
│       ├── web-saas.md
│       ├── mobile.md
│       ├── internal-tool.md
│       └── api-only.md
├── prompts/                           # reusable subagent prompt templates
│   ├── plan/
│   ├── build/
│   ├── review/
│   └── execute/
├── checklists/                        # DoD and verification checklists
│   ├── module-dod.md
│   ├── pr-checklist.md
│   ├── production-readiness.md
│   └── pre-portfolio.md
├── memory/
│   ├── lessons.md                     # append-only lessons across all projects
│   └── lessons-by-project/            # per-project lesson snapshots
├── templates/
│   ├── claude-md/CLAUDE.md            # the CLAUDE.md template
│   ├── readme/README.md               # project README template
│   └── env/.env.example               # env template
└── scripts/
    └── init-project.sh                # bootstrap a new project
```

---

## The Promise

Use Shipkit consistently and:

- **You never start from zero.** Every project inherits the accumulated lessons of every prior project.
- **Quality is the default, not the goal.** The DoD checklists make "good enough" the floor, not the ceiling.
- **Agents are aligned.** Every Claude Code session reads the same CLAUDE.md + gold standard + lessons. No more "the agent did its own thing."
- **You ship fast AND ship sturdy.** The phases are designed for the weeks-not-months pace without skipping the production-readiness work.
- **Clients see a system, not a hacker.** Showing a client your Shipkit-based process is a competitive advantage.

---

## License

Personal use by CJ Jutba. Fork at will.
