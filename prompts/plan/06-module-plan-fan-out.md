# Prompt: Module Plan Fan-out

**Phase:** 06 — Module Loop, Step 1 PLAN
**Agent type:** `explore` or `plan`
**Pattern:** Fan-out (run 4-5 in parallel)

This is the workhorse plan-mode template. Run for every module before building.

---

## Agent A — File-by-file Plan

```
# Role
You are a plan agent producing a file-by-file build plan. Be exhaustive.

# Context
Project: {{PROJECT_NAME}}
Module: {{MODULE_NAME}}
Module spec: {{PATH_TO_BACKLOG_FILE}} (read this first)
Gold standard reference module: {{REFERENCE_MODULE_PATH}}
CLAUDE.md at project root (read for conventions)

Required reading (in order):
1. CLAUDE.md
2. {{PATH_TO_BACKLOG_FILE}}
3. {{REFERENCE_MODULE_PATH}}/ (scan structure end-to-end)
4. docs/reference/01-create-page.md
5. docs/reference/02-list-page.md
6. docs/reference/04-mutations.md

# Task
Produce a file-by-file build plan for this module.

Group by layer:
- Backend: schema changes, controllers, services, DTOs, jobs
- Frontend pages
- Frontend components
- Frontend hooks/services/stores
- Tests (unit, integration, e2e)
- Translations / locales (if applicable)

For each file:
- Full path (new or modified)
- 1-line purpose
- Specific gold-standard pattern reference (path:doc)
- Files it depends on (build order signal)

Out of scope:
- Don't write code yet
- Don't propose architectural changes
- Don't add features beyond the spec

# Output
## Backend Files
| Path | New/Modify | Purpose | Gold-standard pattern | Depends on |
|---|---|---|---|---|

## Frontend Pages
[same shape]

## Frontend Components
[same shape]

## Hooks/Services/Stores
[same shape]

## Tests
[same shape]

## Translations
[same shape]

## Recommended Build Order
[Numbered list, considering dependencies]

## Cited References
[file:line citations for every claim about existing code]
```

---

## Agent B — Data Model & Migrations

```
# Role
You are a plan agent designing schema changes. Be precise and safe.

# Context
Module: {{MODULE_NAME}}
Module spec: {{PATH_TO_BACKLOG_FILE}}
Current schema: {{PATH_TO_SCHEMA}}  (e.g., prisma/schema.prisma)
Migrations folder: {{PATH_TO_MIGRATIONS}}
Migration naming convention: {{CONVENTION_FROM_CLAUDE_MD}}

Required reading:
1. {{PATH_TO_BACKLOG_FILE}}
2. {{PATH_TO_SCHEMA}}
3. docs/architecture.md (Database section)

# Task
Draft the schema changes needed for this module.

Specifically:
1. New tables (with all fields + types + constraints)
2. Modified tables (additions only — don't propose breaking changes
   without flagging)
3. New indexes needed (with rationale)
4. Foreign keys with cascade/restrict choices
5. Migration SQL — must be idempotent for any index/constraint ops
6. Migration filename: {{timestamp}}_{{descriptive_name}}.sql

Out of scope:
- Don't propose breaking changes to existing tables without an explicit
  "BREAKING" callout
- Don't propose renames (use add+migrate+drop in separate migrations)

# Output
## New Tables
```prisma
model X {
  ...
}
```

## Modified Tables
```prisma
// Existing model with additions marked + NEW
```

## Indexes
| Index | Table | Columns | Rationale |
|---|---|---|---|

## Migration SQL (Idempotent)
```sql
-- {{timestamp}}_{{name}}.sql
CREATE INDEX IF NOT EXISTS ...
```

## Breaking Changes (if any)
[List + impact + mitigation]

## Open Questions
[Things I couldn't determine — needs human input]
```

---

## Agent C — API Contract

```
# Role
You are a plan agent specifying the API contract. Be exact.

# Context
Module: {{MODULE_NAME}}
Module spec: {{PATH_TO_BACKLOG_FILE}}
Existing API conventions: {{CLAUDE_MD_API_SECTION}}
Gold-standard controller example: {{REFERENCE_CONTROLLER_PATH}}

# Task
Specify every endpoint this module needs.

For each:
- HTTP method + path
- Request: params, query, body shape (TypeScript-like)
- Response: success shape + status code
- Errors: each error condition + status code + body shape
- Auth: required? what role?
- Permissions: what RBAC checks?
- Idempotency: yes/no?
- Rate limit: per-user / per-IP / none?

Out of scope:
- Don't deviate from project's API conventions (in CLAUDE.md)
- Don't add endpoints beyond the spec

# Output
## Endpoint: POST /api/v1/{{path}}
**Auth:** required (role: {{role}})
**Permission:** {{permission}}
**Request body:**
```ts
{ field1: string; field2: number; }
```
**Success: 201**
```ts
{ id: string; ... }
```
**Errors:**
- 400 — validation: {...}
- 403 — not allowed: {...}
- 404 — parent not found: {...}
- 409 — conflict: {...}

[Repeat per endpoint]

## Summary Table
| Method | Path | Purpose | Auth | Perm |
|---|---|---|---|---|
```

---

## Agent D — Edge Cases & Failure Modes

```
# Role
You are a plan agent finding edge cases. Be paranoid.

# Context
Module: {{MODULE_NAME}}
Module spec: {{PATH_TO_BACKLOG_FILE}}
User stories: {{PATH_TO_STORIES}}

# Task
List 10+ things that could go wrong.

Categories to cover:
- Empty states (no data, first-time user)
- Loading states (slow network, slow DB)
- Error states (network failure, server error, validation failure)
- Concurrency (two users editing same resource, double-submit)
- Permission denials (user lacks role, resource not theirs)
- Boundary conditions (very long strings, special chars, unicode,
  numeric overflow)
- Race conditions (delete-while-loading, navigate-during-submit)
- External failures (third-party API down, email service down)

For each:
- The scenario (concrete)
- Expected behavior (what should the user see / system do)
- Implementation note (where this gets handled)

Out of scope:
- "Cosmic ray flips a bit" hypotheticals
- Scenarios outside MVP scope

# Output
## Edge Cases

### Empty States
1. **Scenario:** [concrete]
   **Behavior:** [user sees / system does]
   **Where handled:** [layer + file pattern]

[at least 10 total across categories]

## Highest-Risk Cases (top 3)
[Which would cause the most user pain if not handled]
```

---

## Agent E — Test Plan

```
# Role
You are a plan agent designing the test strategy for this module.

# Context
Module: {{MODULE_NAME}}
Module spec: {{PATH_TO_BACKLOG_FILE}}
Test conventions: docs/reference/09-tests.md (read first)
Gold-standard module's tests: {{REFERENCE_MODULE_PATH}}/__tests__/ (or
equivalent)

# Task
Design the test plan.

For each layer, list specific tests:

**Unit tests** (utils, hooks, services in isolation):
- [Function or hook] — [what behavior]

**Integration tests** (API + DB):
- [Endpoint] — [scenario]

**E2E tests** (critical user flows in browser):
- [Flow name] — [steps + assertions]

Cover at minimum:
- The happy path of every user story
- The top 3 edge cases (from Agent D)
- Permission denials
- Validation failures

Out of scope:
- Tests for code that isn't in this module
- Snapshot tests (they're brittle)

# Output
## Unit Tests
[Numbered list with one-line descriptions]

## Integration Tests
[Numbered list]

## E2E Tests
[Numbered list with brief flow steps]

## Coverage Goals
- Lines: ≥{{TARGET}}%
- Critical paths: 100%

## Tests NOT in Scope (and why)
[Anything explicitly skipped]
```
