# 04 — Mutation Patterns (Create / Update / Delete + Optimistic UI)

> Canonical mutation patterns: hook structure, optimistic updates, rollback, cache invalidation, feedback, deduplication.

**Pattern family:** Mutations
**Stack assumption:** TanStack Query (or stack equivalent)

---

## Purpose

Every mutation in the app follows the same pattern: a hook that wraps a service call, applies an optimistic update where appropriate, surfaces success/error feedback, and updates cache. No mutation logic lives in components.

---

## The Three Mutation Shapes

### Shape 1: Plain Create (no optimistic)

For creates that redirect to a detail page. Optimistic insert is noise — we navigate away anyway.

```typescript
export function useCreateX() {
  const qc = useQueryClient();
  return useMutation({
    mutationFn: (input: CreateXInput) => xService.create(input),
    onSuccess: (created) => {
      toast.success('X created');
      qc.invalidateQueries({ queryKey: ['x', 'list'] });
      // Pre-populate the detail cache to avoid re-fetch on redirect
      qc.setQueryData(['x', 'detail', created.id], created);
    },
    onError: (error) => toast.error(humanizeError(error)),
  });
}
```

### Shape 2: Optimistic Update (in-place)

For updates that should feel instant: toggles, inline edits, status changes.

```typescript
export function useUpdateX() {
  const qc = useQueryClient();
  return useMutation({
    mutationFn: ({ id, patch }: { id: string; patch: UpdateXInput }) =>
      xService.update(id, patch),

    onMutate: async ({ id, patch }) => {
      // Cancel in-flight queries that might overwrite our optimistic update
      await qc.cancelQueries({ queryKey: ['x', 'detail', id] });
      await qc.cancelQueries({ queryKey: ['x', 'list'] });

      // Snapshot current state
      const prevDetail = qc.getQueryData<X>(['x', 'detail', id]);
      const prevLists = qc.getQueriesData<XListResponse>({ queryKey: ['x', 'list'] });

      // Apply optimistic update
      if (prevDetail) {
        qc.setQueryData<X>(['x', 'detail', id], { ...prevDetail, ...patch });
      }
      prevLists.forEach(([key, list]) => {
        if (!list) return;
        qc.setQueryData<XListResponse>(key, {
          ...list,
          data: list.data.map((x) => (x.id === id ? { ...x, ...patch } : x)),
        });
      });

      return { prevDetail, prevLists };
    },

    onError: (error, _vars, ctx) => {
      // Rollback
      if (ctx?.prevDetail) qc.setQueryData(['x', 'detail', ctx.prevDetail.id], ctx.prevDetail);
      ctx?.prevLists.forEach(([key, list]) => qc.setQueryData(key, list));
      toast.error(humanizeError(error));
    },

    onSettled: (_data, _err, { id }) => {
      // Always refetch to ensure consistency (server may have computed fields)
      qc.invalidateQueries({ queryKey: ['x', 'detail', id] });
      qc.invalidateQueries({ queryKey: ['x', 'list'] });
    },
  });
}
```

### Shape 3: Optimistic Delete (with undo)

For deletes that need to feel instant + offer undo (best practice for non-destructive deletes).

```typescript
export function useDeleteX() {
  const qc = useQueryClient();
  return useMutation({
    mutationFn: (id: string) => xService.delete(id),

    onMutate: async (id) => {
      await qc.cancelQueries({ queryKey: ['x', 'list'] });
      const prevLists = qc.getQueriesData<XListResponse>({ queryKey: ['x', 'list'] });
      const deletedItem = prevLists
        .flatMap(([, list]) => list?.data ?? [])
        .find((x) => x.id === id);

      prevLists.forEach(([key, list]) => {
        if (!list) return;
        qc.setQueryData<XListResponse>(key, {
          ...list,
          data: list.data.filter((x) => x.id !== id),
          meta: { ...list.meta, total: list.meta.total - 1 },
        });
      });
      return { prevLists, deletedItem };
    },

    onSuccess: (_data, id, ctx) => {
      toast.success(t('x.deleted', 'X deleted'), {
        action: ctx?.deletedItem
          ? { label: 'Undo', onClick: () => undoDeleteX(id) }
          : undefined,
      });
    },

    onError: (error, _id, ctx) => {
      ctx?.prevLists.forEach(([key, list]) => qc.setQueryData(key, list));
      toast.error(humanizeError(error));
    },

    onSettled: () => qc.invalidateQueries({ queryKey: ['x', 'list'] }),
  });
}
```

---

## When to Use Optimistic vs Not

| Action | Optimistic? | Why |
|---|---|---|
| Create + redirect | No | We navigate away; cache invalidate on success |
| Create + stay (e.g., adding a comment) | Yes | User expects instant feedback |
| Update single field (status, toggle) | Yes | Instant feels right |
| Update full form | Usually no | Form is a focused interaction; spinner OK |
| Delete from list | Yes | Removal feels instant |
| Bulk operations | No (mostly) | Need server result for which succeeded/failed |
| Long-running operations (>1s server) | No | User expects to wait; show progress |

---

## The Mutation UX Matrix

Every mutation has FOUR phases. Each gets its own UX:

| Phase | Visual | Functional |
|---|---|---|
| Idle | Button enabled | Click triggers |
| Pending | Button disabled + spinner | No re-trigger possible |
| Success | Button enabled OR navigate away | Toast + cache updated |
| Error | Button enabled (re-clickable) | Toast + rollback + map field errors if 422 |

If using optimistic updates, the UI updates BEFORE pending — but the button still shows pending until server confirms (so user knows it's not done yet).

---

## Cache Update Patterns

Three approaches, in order of preference:

### A. Targeted setQueryData (best for known shapes)

```typescript
qc.setQueryData<X>(['x', 'detail', id], (old) => old ? { ...old, ...patch } : undefined);
```

### B. invalidateQueries (always works)

```typescript
qc.invalidateQueries({ queryKey: ['x'] });  // refetch all x queries
```

### C. Combined (optimistic + invalidate on settled)

Best of both: instant via setQueryData, source-of-truth via invalidate on settled.

---

## Own-Action Deduplication (if real-time)

If you have WebSocket events that broadcast changes (see `08-realtime.md`), you'll receive your own changes back. Without dedup, your optimistic update gets "double-applied":

```typescript
// In mutation hook
mutationFn: async (input) => {
  const tempId = nanoid();
  ownActionTracker.add(tempId);
  try {
    return await xService.update(input, { headers: { 'X-Op-Id': tempId } });
  } finally {
    setTimeout(() => ownActionTracker.remove(tempId), 5000);
  }
}

// In WebSocket handler
if (ownActionTracker.has(event.opId)) return; // ignore our own
```

---

## Checklist

- [ ] One hook per mutation in `features/<entity>/hooks/`
- [ ] Mutation hook is the ONLY place cache updates live
- [ ] Toast on success
- [ ] Toast on error (humanized)
- [ ] Optimistic where appropriate (per matrix above)
- [ ] Rollback on error if optimistic
- [ ] `onSettled` always invalidates for consistency
- [ ] Button shows pending state
- [ ] Button disabled during pending (no double-submit)
- [ ] Server validation errors (422) mapped to form fields
- [ ] Destructive actions show confirmation (dialog or undo-toast)
- [ ] Own-action dedup if real-time sync is in play
- [ ] No mutation logic in components (only hook calls)
- [ ] All strings via `t()` if i18n

---

## Pitfalls

- **No await on mutateAsync** → races and silent failures. Always await if you do anything after.
- **Optimistic update without rollback** → user sees fake-success state forever on error. ALWAYS have onError rollback.
- **Forgetting onSettled invalidate** → cache drifts. Server may compute fields (updatedAt, computed totals) that pure optimistic update can't predict.
- **Confirming destructive actions with `confirm()` (browser dialog)** → ugly, blocks tab, can't style. Use a proper dialog.
- **Toast for every mutation success** → noisy. Reserve toasts for confirmation that matters; silent success for trivial toggles.
- **Optimistic create without ID** → can't render the new item; assign a `tempId` and replace on success.

---

## Related Patterns

- `01-create-page.md`, `02-list-page.md` — where mutations get triggered
- `05-error-handling.md` — error mapping
- `06-states.md` — pending state UX
- `08-realtime.md` — dedup with real-time events

---

## Last Updated

YYYY-MM-DD — by `<project>`
