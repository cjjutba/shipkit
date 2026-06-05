# 13 — Bulk Operations

> Select multiple rows, act on all of them, handle partial failures, undo.

**Pattern family:** Bulk actions

---

## Purpose

When users routinely act on multiple items at once (delete 10 emails, archive 50 tickets, assign 20 tasks), make it efficient and safe.

---

## The Pattern

```
┌─────────────────────────────────────────────────────────────┐
│  1. SELECT MODE     Toggle checkboxes per row OR "select all"│
│  2. ACTION BAR      Appears with N selected + available ops │
│  3. CONFIRM         Confirmation dialog (destructive only)  │
│  4. EXECUTE         Bulk API call OR queued operation       │
│  5. PROGRESS        Inline progress (toast or banner)       │
│  6. RESULT          Show N succeeded, M failed              │
│  7. UNDO            Where reversible, offer undo (10s)      │
└─────────────────────────────────────────────────────────────┘
```

---

## Selection State

```typescript
// hooks/useSelection.ts
export function useSelection<T extends { id: string }>(items: T[]) {
  const [selected, setSelected] = useState<Set<string>>(new Set());

  const isAllSelected = items.length > 0 && items.every((i) => selected.has(i.id));
  const isPartiallySelected = selected.size > 0 && !isAllSelected;

  const toggle = (id: string) => setSelected((s) => {
    const next = new Set(s);
    next.has(id) ? next.delete(id) : next.add(id);
    return next;
  });

  const toggleAll = () => setSelected(
    isAllSelected ? new Set() : new Set(items.map((i) => i.id))
  );

  const clear = () => setSelected(new Set());

  return { selected, isAllSelected, isPartiallySelected, toggle, toggleAll, clear, count: selected.size };
}
```

Reset selection on page/filter change.

---

## Action Bar

Floats at the bottom (or top) when N > 0.

```typescript
{selection.count > 0 && (
  <div className="fixed bottom-4 left-1/2 -translate-x-1/2 bg-white shadow-lg rounded-lg p-3 flex items-center gap-3" role="region" aria-label="Bulk actions">
    <span>{selection.count} selected</span>
    <Button variant="outline" onClick={onArchive}>Archive</Button>
    <Button variant="outline" onClick={onAssign}>Assign…</Button>
    <Button variant="destructive" onClick={onDelete}>Delete</Button>
    <Button variant="ghost" onClick={selection.clear}>Clear</Button>
  </div>
)}
```

---

## Bulk API Endpoint

```
POST /api/v1/x/bulk
Body: { ids: string[], action: 'delete' | 'archive' | 'assign', payload?: any }
Response: {
  succeeded: string[],
  failed: { id: string, code: string, message: string }[]
}
```

Never call N individual endpoints from the client. One bulk request, server orchestrates.

Server processes individually but in parallel (with concurrency limit), returns aggregate.

```typescript
// Backend
async bulkDelete(ids: string[], user: AuthUser) {
  const succeeded: string[] = [];
  const failed: { id: string; code: string; message: string }[] = [];

  await pMap(ids, async (id) => {
    try {
      await this.delete(id, user);
      succeeded.push(id);
    } catch (e) {
      failed.push({ id, code: e.code ?? 'UNKNOWN', message: e.message });
    }
  }, { concurrency: 10 });

  return { succeeded, failed };
}
```

---

## Async / Long-Running Bulk

If bulk could take >5s (e.g., bulk export, bulk email), use a background job.

```
POST /api/v1/x/bulk → 202 Accepted, returns { jobId }
GET /api/v1/jobs/:jobId → { status, progress, result }
```

Frontend polls or subscribes via WebSocket. Show progress bar.

---

## Result UX

```typescript
const result = await bulkDelete.mutateAsync(selection.selected);

if (result.failed.length === 0) {
  toast.success(`${result.succeeded.length} items deleted`);
} else if (result.succeeded.length === 0) {
  toast.error(`Failed to delete any items`);
} else {
  toast.warning(
    `${result.succeeded.length} deleted, ${result.failed.length} failed`,
    { action: { label: 'View errors', onClick: () => showErrorDialog(result.failed) } }
  );
}
```

Always tell user the truth: succeeded + failed counts, not just "done".

---

## Undo for Reversible Actions

```typescript
toast.success(`${count} items archived`, {
  action: { label: 'Undo', onClick: () => unarchive(ids) },
  duration: 10_000,
});
```

For destructive actions (delete), prefer soft-delete + restore window over hard delete. Or use confirmation dialog instead of undo.

---

## Confirmation Dialogs (for destructive)

```typescript
<ConfirmDialog
  open={confirmOpen}
  onOpenChange={setConfirmOpen}
  title={`Delete ${selection.count} items?`}
  description="This cannot be undone."
  confirmLabel="Delete"
  destructive
  onConfirm={async () => {
    await bulkDelete.mutateAsync(Array.from(selection.selected));
    selection.clear();
  }}
/>
```

For very destructive (delete >10 items): require typing the count or name.

```typescript
// "Type DELETE to confirm"
```

---

## Selection Across Pages

Tricky. User selects 5 on page 1, navigates to page 2. Should selection persist?

Two strategies:

**Strategy 1: Selection persists across pages**
- Action bar shows "5 selected (across pages)"
- "Select all 247 matching" option

**Strategy 2: Selection resets on page change**
- Simpler; matches user mental model in some contexts (file manager)

Pick one based on use case. Strategy 1 is more common for bulk-action-heavy apps.

---

## Checklist

- [ ] Selection state hook
- [ ] Checkboxes per row, "select all" in header
- [ ] Indeterminate state on header checkbox when partial
- [ ] Action bar appears when >0 selected
- [ ] Action bar accessible (keyboard, screen reader announcement)
- [ ] Bulk endpoint: ONE call, server orchestrates
- [ ] Result distinguishes succeeded/failed
- [ ] Partial failure clearly communicated
- [ ] Destructive ops require confirmation
- [ ] Very destructive ops (>N items) require additional confirmation
- [ ] Reversible ops offer undo (10s toast action)
- [ ] Long-running bulk uses background job + progress
- [ ] Selection cleared after successful action
- [ ] Selection cleared on filter/sort change
- [ ] Cross-page selection strategy decided + consistent

---

## Pitfalls

- **N individual API calls from client** → DOS your own server, awful UX, no transactionality
- **"Done" with no detail** → user doesn't know if all succeeded
- **No confirmation on bulk delete** → catastrophic mistakes
- **Selection wiped silently on page change** → infuriating
- **No keyboard support on checkboxes** → keyboard users can't bulk-select
- **Bulk endpoint that's all-or-nothing** → 1 failure rolls back 99 successes
- **No progress for long-running** → user thinks app froze

---

## Last Updated

YYYY-MM-DD — by `<project>`
