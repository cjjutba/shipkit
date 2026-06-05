# Phase 03 — Scaffold & Conventions

**Owner:** Agents (CJ verifies at each milestone)
**Time:** half-day to 1 day
**Inputs:** `docs/tech-stack.md`, `docs/architecture.md`
**Outputs:** Working repo with green CI, CLAUDE.md complete, preview + production environments live

---

## Goal

Set up the repo, tooling, and conventions ONCE so every future agent invocation has consistent foundation. Cutting corners here cascades into every future module.

---

## Step 3.1: Bootstrap

Use one focused execute agent with this prompt template (`prompts/execute/03-scaffold.md`):

> Bootstrap a [project type] using [stack from docs/tech-stack.md], following the folder structure in `docs/architecture.md`.
>
> Requirements:
> - Get to "hello world" — homepage loads, API responds, DB connects, auth works for a single test user
> - Configure TypeScript strict mode
> - Configure ESLint + Prettier per the stack preset
> - Configure git with appropriate `.gitignore`
> - Add `.env.example` documenting required env vars
> - Add basic README with run instructions
>
> Do NOT:
> - Add features beyond hello world
> - Install dependencies not listed in the stack doc
> - Skip TypeScript strict
>
> Definition of Done:
> - [ ] `<build command>` succeeds
> - [ ] `<lint command>` succeeds with zero warnings
> - [ ] `<typecheck command>` succeeds
> - [ ] App boots locally
> - [ ] One test user can sign in
> - [ ] `.env.example` complete

**Verify the agent's work yourself.** Don't trust "it works" — actually boot it.

---

## Step 3.2: Write the CLAUDE.md

This is the single most important artifact in the project.

Copy `~/Projects/shipkit/templates/claude-md/CLAUDE.md` to project root. Fill in every `<<PLACEHOLDER>>`:

- `<<PROJECT_NAME>>`
- `<<WEB_APP | MOBILE_APP | SAAS | INTERNAL_TOOL>>`
- `<<ONE_SENTENCE_PITCH>>` (from vision)
- `<<TARGET_USER_DESCRIPTION>>`
- `<<BUILD_COMMAND>>`, `<<LINT_COMMAND>>`, etc.
- Folder structure (from `docs/architecture.md`)
- Tech stack summary (from `docs/tech-stack.md`)
- Conventions table (naming, imports, commits, API)
- Domain terms (from `docs/prd.md`)
- DB workflow (from `docs/architecture.md`)
- Reference module name will be filled in Phase 04 — leave as `<<REFERENCE_MODULE_NAME>>` for now

**Read it end-to-end after filling in.** If anything's vague, agents will guess (badly). Sharpen vague rules.

---

## Step 3.3: Set Up Agent Infrastructure

Create these directories and seed files:

```
docs/
  reference/      # (empty for now, filled in Phase 04)
  backlog/        # (empty for now, filled in Phase 05)
  STATE.md        # current phase tracker
memory/
  lessons.md      # append-only lessons (starts empty)
prompts/          # (copy from ~/Projects/shipkit/prompts/)
checklists/       # (copy from ~/Projects/shipkit/checklists/)
```

Initial `memory/lessons.md`:
```markdown
# Project Lessons

Append-only. Format per entry: ## YYYY-MM-DD — Title
Then: Context / Lesson / Action taken / How to avoid in future.

Inherited Shipkit lessons: see ~/Projects/shipkit/memory/lessons.md
```

Initial `docs/STATE.md`:
```markdown
# Project State

Current phase: 03 — Scaffold (in progress)

Once Phase 03 complete:
Next phase: 04 — Gold Standard Reference Module
Next file: docs/phases/04-gold-standard.md
```

---

## Step 3.4: CI/CD Foundation (do NOT skip)

Set up before any module work. Reason: every future module is validated by CI. Retrofitting CI across 20 modules is painful.

### Minimum CI

On every PR, run:
- Build
- Lint
- Type-check
- Tests
- Format check

Use one execute agent:

> Set up GitHub Actions (or [chosen CI]) for this repo. On every PR to main: run build, lint, typecheck, test, format check. Fail PR if any fail. Use the commands from CLAUDE.md.
>
> Also set up:
> - Branch protection on main (require PR, require status checks, no force-push)
> - Auto-deploy preview environments on PR (if using Vercel/Netlify/Railway)
> - Production deploy on merge to main
>
> Do NOT touch any application code.

### Verify

- Open a trivial PR (e.g., README typo fix). CI must run and pass.
- Open a PR that introduces an obvious lint error. CI must fail.
- Verify preview environment URL works.
- Verify production deploys on merge.

---

## Step 3.5: Hello-World in Production

End the phase with production deployed. Even just a "Coming Soon" page.

Reasons:
- Forces all production-environment issues to surface early
- Gives you a real URL for the project (use in docs, share, etc.)
- Catches SSL, DNS, env var, build-vs-runtime issues now, not in Phase 09

---

## The Discipline

- **Don't start Phase 04 until Phase 03 is rock-solid.** Every shortcut here compounds into pain later.
- **Verify every claim.** Agent says CI works → open a PR and check. Agent says deploy works → visit the URL.
- **CLAUDE.md is non-negotiable.** Every placeholder filled in. Read end-to-end. Sharpen vague rules.
- **No application code yet.** Hello world only. Save real building for Phase 04.

---

## Ready for Phase 04 when

- [ ] Build / lint / typecheck / test all pass locally
- [ ] CI runs on PR and gates merge
- [ ] Preview deploys work
- [ ] Production deploys work (hello world or coming-soon page is live)
- [ ] `.env.example` is complete and accurate
- [ ] `CLAUDE.md` has zero unfilled placeholders
- [ ] `docs/STATE.md` exists and is current
- [ ] `memory/lessons.md` exists with header
- [ ] `prompts/`, `checklists/` copied from Shipkit
- [ ] You've opened the deployed URL and it loads
- [ ] One test user can sign in on production

---

## Common Failures

| Failure | Symptom | Fix |
|---|---|---|
| Skipped CI | Bugs only caught by hand | Build CI now, even if tedious |
| Vague CLAUDE.md | Agents guess in Phase 06 | Sharpen with concrete examples |
| Skipped production deploy | SSL/env surprise in Phase 09 | Deploy hello world now |
| Lint warnings ignored | Pile up by Phase 06 | Zero-warning policy from day 1 |
| `.env.example` incomplete | Future engineer can't run it | Document every var |

---

## Update `docs/STATE.md`

```markdown
Current phase: 04 — Gold Standard Reference Module
Phase 03 completed: <date>
Production URL: <url>
Preview pattern: <url pattern>
CI: <link>
Next steps: see docs/phases/04-gold-standard.md
```
