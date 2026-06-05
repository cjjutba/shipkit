# CLAUDE.md

Guidelines for Claude Code in this repository. **Read Critical Rules first. Built from Shipkit.**

> **Placeholder convention:** Anything in `<<DOUBLE_ANGLE_BRACKETS>>` must be filled in during project setup (Phase 03). Anything in `[brackets]` is an example you should replace.

---

## Project Overview

**Project:** <<PROJECT_NAME>>
**Type:** <<WEB_APP | MOBILE_APP | SAAS | INTERNAL_TOOL>>
**Owner:** CJ Jutba
**Stack:** <<see docs/tech-stack.md for full detail>>

**One-liner:** <<ONE_SENTENCE_PITCH>>

**Primary user:** <<TARGET_USER_DESCRIPTION>>

**Scope reference:** `docs/prd.md` and the explicit no-list in `vision.md`.

---

## Critical Rules — READ FIRST

### NEVER — General
- Run dev servers without explicit user request
- Run destructive DB commands (`db push`, `db seed`, `migrate reset`, drop, truncate) without explicit user request
- Use `db push` for schema changes — ALWAYS use migrations (`prisma migrate dev` or stack equivalent)
- Create summary docs, README files, or documentation after code changes (unless explicitly requested)
- Add new dependencies without explicit need and approval
- Use `any` type or skip TypeScript strict mode
- Guess product/architectural decisions — check `docs/` first, then ask via `ask_user`
- Hardcode user-facing strings if i18n is in play — wrap in `t()` with English default

### NEVER — Git & File Safety
- `git stash`/`stash pop`, `git revert`, `git checkout -- <file>`, `git restore`, `git checkout .`
- `git reset` (any mode), `git clean -f`, `git clean -fd`
- `git add .` or `git add -A` — always stage specific files by name
- Modify, "fix", or "clean up" files you didn't create or weren't asked to change
- If working tree is dirty: work around it, do not touch unrelated files
- Force-push to `main` or any protected branch

### NEVER — Parallel / Multi-Agent Sessions
- Touch files outside your current task's declared scope
- "Check" or "fix" unrelated files
- If build fails on files you didn't modify: IGNORE — out of scope
- Start cascading fix loops
- Run `pnpm install` / `npm install` / `bun install` unless explicitly told
- Modify shared config (`package.json`, `tsconfig.json`, `vite.config.ts`, build configs, lint configs) unless that IS your task
- Edit barrel/`index.ts` exports unless adding an export you created
- Stage anything other than the files for your specific task

### NEVER — Scope
- Add features not in the current phase's scope
- Refactor unrelated code while doing other work
- "Improve" code that wasn't part of the task
- Suggest scope expansions inside an implementation task (use the backlog instead)

### ALWAYS
- Read `docs/STATE.md` at session start to know the current phase
- Read `docs/PRINCIPLES.md` (Shipkit principles inherited per project)
- Read relevant `docs/reference/` files BEFORE any pattern work
- Read the actual file being modified BEFORE editing
- Follow gold-standard patterns established in Phase 04
- Use `ask_user` with clickable options for material decisions
- Cite `file:line` for every codebase claim
- Run the DoD checklist before declaring work complete
- Verify build + lint + tests pass for your scope before saying you're done
- Use specific file paths when staging git changes
- Capture lessons in `memory/lessons.md` when something non-obvious is learned

---

## Commands

**Claude CAN run:**
```bash
<<BUILD_COMMAND>>          # e.g., pnpm build
<<LINT_COMMAND>>           # e.g., pnpm lint
<<FORMAT_COMMAND>>         # e.g., pnpm format
<<TYPECHECK_COMMAND>>      # e.g., pnpm typecheck
<<TEST_COMMAND>>           # e.g., pnpm test
git status, git diff, git log, git branch
git add <specific-files>, git commit, git push (non-force)
```

**User-only (Claude NEVER runs without explicit instruction):**
```bash
<<DEV_COMMAND>>            # e.g., pnpm dev
pnpm install / add / remove
prisma migrate (any), db push, db seed
git push --force, git reset (any), git clean
docker / deploy commands
```

After code changes: run `<<BUILD_COMMAND>>` — only fix errors in files YOU modified.

---

## Project Structure

```
<<FILL_IN_FOLDER_STRUCTURE_AFTER_PHASE_03>>
```

See `docs/architecture.md` for the rationale behind this structure.

---

## Tech Stack (Summary)

<<FILL_IN_FROM_docs/tech-stack.md>>

Full details: `docs/tech-stack.md`. Architecture: `docs/architecture.md`.

---

## Conventions

| Type | Pattern | Example |
|------|---------|---------|
| Components | `<<COMPONENT_NAMING>>` | `<<EXAMPLE>>` |
| Hooks | `<<HOOK_NAMING>>` | `<<EXAMPLE>>` |
| Services | `<<SERVICE_NAMING>>` | `<<EXAMPLE>>` |
| Stores | `<<STORE_NAMING>>` | `<<EXAMPLE>>` |
| DTOs | `<<DTO_NAMING>>` | `<<EXAMPLE>>` |
| Tests | `<<TEST_NAMING>>` | `<<EXAMPLE>>` |

**Imports order:** External → internal alias (`@/`) → relative
**Commits:** Conventional (`feat:`, `fix:`, `refactor:`, `docs:`, `chore:`, `test:`)
**API:** Base `<<API_BASE_PATH>>` · Response shape `<<RESPONSE_SHAPE>>`
**i18n:** <<I18N_NOTES_OR_"N/A">>

---

## Domain Terms

<<FILL_IN_DOMAIN_VOCABULARY>>

| Term | Definition |
|---|---|
| [Term] | [What it means in this product] |

---

## Migrations & DB Workflow

<<FILL_IN_FROM_docs/architecture.md_database_section>>

**Critical:**
- Never `db push` in any environment
- Always create a migration file alongside any schema change
- Index/constraint operations MUST be idempotent (`IF NOT EXISTS`, `IF EXISTS`)
- Commit migrations atomically with the schema change

---

## Gold Standard

Every module MUST follow gold-standard patterns. **<<REFERENCE_MODULE_NAME>>** is the reference implementation (built in Phase 04).

**Before any CRUD/form/list/mutation work:** read relevant `docs/reference/` file(s) AND scan the reference module's implementation. Replicate patterns; adapt names and business logic.

| Task | Read |
|------|------|
| Create page | `docs/reference/01-create-page.md` |
| List page | `docs/reference/02-list-page.md` |
| Form patterns | `docs/reference/03-forms.md` |
| Mutations + optimistic UI | `docs/reference/04-mutations.md` |
| Error handling | `docs/reference/05-error-handling.md` |
| Loading + empty states | `docs/reference/06-states.md` |
| RBAC / permissions | `docs/reference/07-rbac.md` |
| Real-time sync | `docs/reference/08-realtime.md` |
| Tests | `docs/reference/09-tests.md` |
| Accessibility | `docs/reference/10-accessibility.md` |

---

## Definition of Done (per module / per PR)

See `checklists/module-dod.md` for the full checklist. Summary:

- [ ] Code in correct layer/folder per architecture
- [ ] TypeScript strict, no `any`
- [ ] Loading/error/empty states present
- [ ] Follows gold-standard patterns (diffed against reference)
- [ ] `<<BUILD_COMMAND>>` passes for your files
- [ ] `<<LINT_COMMAND>>` passes for your files
- [ ] `<<TYPECHECK_COMMAND>>` passes for your files
- [ ] `<<TEST_COMMAND>>` passes for your files (tests added for new behavior)
- [ ] Accessibility: keyboard nav, labels, focus management verified
- [ ] All user-facing strings wrapped (if i18n)
- [ ] No `any`, no `// @ts-ignore`, no `console.log` left behind
- [ ] No new dependencies (or approved)
- [ ] No shared config modified (or approved)
- [ ] Schema changes have a migration file
- [ ] Only specific files staged (no `git add .`)
- [ ] Manually verified in browser/app
- [ ] Lesson captured if anything non-obvious learned

---

## Subagent Rules

- Only spawn subagents when running **multiple in parallel** (Fan-out / Specialist Council / Map-Reduce). One subagent ≠ value.
- Non-forked subagents have **zero context** — write self-contained prompts (Role, Context, Task, Method, Output).
- Subagent outputs are **untrusted** — always verify, especially execute agents.
- Use `forked: true` when continuing parent work; non-forked when truly independent.
- See `prompts/` for reusable templates.

---

## When to Ask vs. Decide

**Ask** (`ask_user` with clickable options) when:
- Architectural decision with real downstream impact
- Material scope ambiguity (could change what gets built)
- Irreversible action
- Preference that can't be inferred

**Decide** when:
- Clearly within established patterns
- Reversible and minor
- Common-sense default exists
- Already covered by CLAUDE.md / `docs/reference/`

---

## Lesson Capture

Append to `memory/lessons.md` when:
- A non-obvious convention was discovered
- A pitfall was hit (or almost hit)
- A pattern decision had non-obvious rationale
- An agent consistently misunderstood something — the prompt needs adjusting

Do NOT add lessons for:
- Task-specific details (those live in commits / PRs)
- Obvious conventions already in CLAUDE.md
- Temporary workarounds

---

## Phase State

Current phase: see `docs/STATE.md`.

If `docs/STATE.md` doesn't exist, you are at Phase 00 — Validation. The human handles it. Wait.

---

## Shipkit Inheritance

This CLAUDE.md is generated from the Shipkit template at `~/Projects/shipkit/templates/claude-md/CLAUDE.md`. Universal principles live in `docs/PRINCIPLES.md`. Phase-specific guidance lives in `docs/phases/`.

If a rule here conflicts with a Shipkit principle, Shipkit wins — flag it and ask CJ to reconcile.
