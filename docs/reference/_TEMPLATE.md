# <NN>-<pattern-name>.md

> Every gold-standard reference doc follows this exact shape. Copy this file into your project's `docs/reference/` during Phase 04 and fill it in as you build the reference module.

---

# <Pattern Name>

**Pattern family:** Create / List / Form / Mutation / State / RBAC / Realtime / Test / A11y / Error
**Reference module:** <module name>
**Reference file(s):** `path/to/canonical/file.ts:Lx-Ly`

---

## Purpose

<1 sentence: what this pattern is for>

---

## The Pattern (canonical)

<1-2 paragraphs: how it works end-to-end>

```typescript
// Canonical code snippet from the reference module.
// Real code, copy-pasted, with file:line citation in a comment.
// Path: src/path/to/file.ts:Lx-Ly
```

---

## Why This Pattern

<Why this approach over alternatives. 2-3 bullets.>

- Reason 1
- Reason 2
- Reason 3

---

## Alternatives Considered

| Alternative | Why rejected |
|---|---|
| <Other approach> | <Reason> |

---

## When to Deviate (rare)

Deviation is allowed only when ALL of these are true:

- [ ] <Condition>
- [ ] <Condition>
- [ ] <Condition>

If you deviate, document why in `memory/lessons.md` and consider updating this pattern.

---

## Checklist (apply to every new use of this pattern)

- [ ] <Specific implementation check>
- [ ] <Specific implementation check>
- [ ] <Specific implementation check>
- [ ] <Test pattern applied per `docs/reference/09-tests.md`>
- [ ] <Loading/error/empty states applied per `docs/reference/06-states.md`>
- [ ] <A11y applied per `docs/reference/10-accessibility.md`>

---

## Pitfalls (from `memory/lessons.md`)

- <Pitfall encountered + how to avoid>
- <Pitfall encountered + how to avoid>

---

## Reference Files

| File | Role | Lines |
|---|---|---|
| `path/to/page.tsx` | Page entry | full |
| `path/to/components/X.tsx` | Component | Lx-Ly |
| `path/to/hooks/useX.ts` | Data hook | full |
| `path/to/services/xService.ts` | API service | full |
| `path/to/__tests__/X.test.ts` | Test pattern | full |

---

## Related Patterns

- `<NN>-<other>.md` — when [condition]
- `<NN>-<other>.md` — when [condition]

---

## Last Updated

YYYY-MM-DD — by <project name>
