# 01 — Create Page Pattern

> Reference pattern for entity creation flows. Establish during Phase 04, follow for every subsequent create flow.

**Pattern family:** Create / new entity
**Reference module (filled per project):** `<<MODULE_NAME>>`
**Reference file(s):** `<<REFERENCE_FILES>>`

---

## Purpose

The canonical end-to-end flow for creating a new entity: routing in, form, validation, submit, success/error feedback, navigation out.

---

## The Pattern (canonical)

A create flow has FIVE distinct concerns, each with a defined home:

```
┌─────────────────────────────────────────────────────────────┐
│  Route          /app/<entity>/new                           │
│       ↓                                                     │
│  Page           pages/<entity>/CreateXPage.tsx              │
│       │   - Page layout, breadcrumb, header                 │
│       │   - Mounts <CreateXForm />                          │
│       ↓                                                     │
│  Form           features/<entity>/CreateXForm.tsx           │
│       │   - useForm + zodResolver                           │
│       │   - Field components (CommonInput, CommonSelect)    │
│       │   - Submit handler delegates to mutation hook       │
│       ↓                                                     │
│  Mutation hook  features/<entity>/hooks/useCreateX.ts       │
│       │   - useMutation wrapping service call               │
│       │   - Optimistic insert (see 04-mutations.md)         │
│       │   - Toast on success/error                          │
│       │   - Cache invalidation                              │
│       ↓                                                     │
│  Service        services/<entity>Service.ts                 │
│       │   - apiClient.post('/api/v1/<entities>', data)      │
│       │   - Returns typed response                          │
│       ↓                                                     │
│  Redirect       navigate(`/app/<entity>/${created.id}`)     │
└─────────────────────────────────────────────────────────────┘
```

### Canonical Code (TypeScript / React)

```typescript
// pages/<entity>/CreateXPage.tsx
import { PageLayout } from '@/components/PageLayout';
import { CreateXForm } from '@/features/<entity>/CreateXForm';
import { useTranslation } from 'react-i18next';

export function CreateXPage() {
  const { t } = useTranslation('<namespace>');
  return (
    <PageLayout
      title={t('x.create.title', 'Create X')}
      breadcrumbs={[
        { label: t('x.list.title', 'X'), href: '/app/x' },
        { label: t('x.create.title', 'Create X') },
      ]}
    >
      <CreateXForm />
    </PageLayout>
  );
}
```

```typescript
// features/<entity>/schemas.ts
import { z } from 'zod';

export const createXSchema = z.object({
  name: z.string().min(1, 'Name is required').max(120),
  description: z.string().max(1000).optional(),
  status: z.enum(['DRAFT', 'ACTIVE']),
});
export type CreateXInput = z.infer<typeof createXSchema>;
```

```typescript
// features/<entity>/CreateXForm.tsx
import { useForm } from 'react-hook-form';
import { zodResolver } from '@hookform/resolvers/zod';
import { useNavigate } from 'react-router-dom';
import { createXSchema, type CreateXInput } from './schemas';
import { useCreateX } from './hooks/useCreateX';
import { CollapsibleSection } from '@/components/CollapsibleSection';
import { Button } from '@/components/ui/button';

export function CreateXForm() {
  const navigate = useNavigate();
  const form = useForm<CreateXInput>({
    resolver: zodResolver(createXSchema),
    defaultValues: { name: '', description: '', status: 'DRAFT' },
  });
  const { mutateAsync, isPending } = useCreateX();

  async function onSubmit(values: CreateXInput) {
    const created = await mutateAsync(values);
    navigate(`/app/x/${created.id}`);
  }

  return (
    <form onSubmit={form.handleSubmit(onSubmit)} className="space-y-6">
      <CollapsibleSection title="Basics" defaultExpanded>
        {/* CommonInput, CommonSelect, etc. */}
      </CollapsibleSection>

      <div className="flex justify-end gap-2">
        <Button type="button" variant="outline" onClick={() => navigate(-1)}>
          Cancel
        </Button>
        <Button type="submit" disabled={isPending}>
          {isPending ? 'Creating…' : 'Create'}
        </Button>
      </div>
    </form>
  );
}
```

```typescript
// features/<entity>/hooks/useCreateX.ts
import { useMutation, useQueryClient } from '@tanstack/react-query';
import { toast } from '@/lib/toast';
import { xService } from '@/services/xService';
import type { CreateXInput } from '../schemas';

export function useCreateX() {
  const qc = useQueryClient();
  return useMutation({
    mutationFn: (input: CreateXInput) => xService.create(input),
    onSuccess: () => {
      toast.success('X created');
      qc.invalidateQueries({ queryKey: ['x'] });
    },
    onError: (error) => {
      toast.error(humanizeError(error));
    },
  });
}
```

---

## Why This Pattern

- **Separation of concerns** — page (layout) ↔ form (fields/validation) ↔ hook (state) ↔ service (API). Each can change without breaking the others.
- **Type-safe end-to-end** — Zod schema is the source of truth for both client validation and inferred TS types.
- **Predictable UX** — await-first submit means button stays disabled until server confirms. No accidental double-submits.
- **Toast + navigate is consistent** — every create flow ends the same way; users build muscle memory.
- **Cache invalidation centralized** — the hook is the one place cache updates live, not scattered in components.

---

## Alternatives Considered

| Alternative | Why rejected |
|---|---|
| Direct service call in component | Couples UI to API; can't reuse; hard to test |
| Formik | Heavier API; RHF has better TS inference and perf |
| Yup for validation | Zod doubles as TS schema source; one tool, two jobs |
| Optimistic insert into list cache | Done for update/delete; for create we redirect to detail, so optimistic adds churn |
| Toast in component | Inconsistent UX across modules; centralize in hook |

---

## When to Deviate (rare)

Deviation is allowed only when ALL true:

- [ ] The entity has a multi-step wizard (then use Wizard pattern — separate doc)
- [ ] The entity creates side-effects in 3+ other entities (then use a Saga pattern)
- [ ] The form submits to a 3rd-party API directly (very rare; usually proxy through your API)

Otherwise: follow the canonical pattern exactly. If you find yourself "improving" it, stop and ask whether the gold standard itself needs updating.

---

## Checklist (apply to every create page)

- [ ] Route under `/app/<entity>/new` (or stack convention)
- [ ] Page wraps form in `PageLayout` with breadcrumbs
- [ ] Form uses `useForm` + `zodResolver(schema)`
- [ ] Zod schema lives in `features/<entity>/schemas.ts`
- [ ] Submit handler awaits the mutation, then navigates
- [ ] Button shows pending state during submit
- [ ] Cancel button uses `navigate(-1)` or explicit list route
- [ ] Validation errors show inline under each field
- [ ] Server errors humanized via `humanizeError(error)`
- [ ] Toast appears on success AND on error
- [ ] Cache invalidated for the list query
- [ ] Form sections use `CollapsibleSection` (per project convention)
- [ ] All strings wrapped with `t()` if i18n applies
- [ ] No native `<select>` (use project's `CommonSelect`)
- [ ] No native `<input type="date">` if locale matters (use date picker)
- [ ] Keyboard submit works (`Enter` in any field submits)
- [ ] Focus moves to first error on submit failure
- [ ] Page title and breadcrumb match
- [ ] Loading state for any async data the form needs (e.g., select options)

---

## Pitfalls (from `memory/lessons.md`)

- **Submitting without awaiting** → user clicks Create, navigates away, mutation fails silently. ALWAYS `await mutateAsync(values)` then navigate.
- **Toast before redirect** → toast unmounts on navigate. Toast lib needs to handle this OR toast in the destination page.
- **Default values mismatch schema** → RHF complains on first render. Defaults MUST satisfy the Zod schema (use `.optional()` or provide real defaults).
- **Forgetting cache invalidation** → list page shows stale data after redirecting from create. Invalidate or `setQueryData`.
- **Resetting form on successful submit unnecessarily** → if you navigate away, no need to reset. If you stay (rare), reset.

---

## Related Patterns

- `03-forms.md` — form patterns (fields, errors, layout)
- `04-mutations.md` — mutation patterns (optimistic, rollback, cache)
- `05-error-handling.md` — error UX
- `06-states.md` — loading/disabled states
- `10-accessibility.md` — focus management, error announcement

---

## Last Updated

YYYY-MM-DD — by `<project>`
