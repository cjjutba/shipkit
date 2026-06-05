# 06 — UI States (Loading / Empty / Error / Skeleton)

> Every data-bound UI has four states. Each gets its own treatment. Consistency across modules.

**Pattern family:** UI states

---

## Purpose

The "four states" rule: every place that shows data MUST handle loading, empty, error, and data states. Inconsistent state handling = the #1 polish gap in shipped apps.

---

## The Four States

```
┌─────────────┐    ┌─────────────┐    ┌─────────────┐    ┌─────────────┐
│   LOADING   │ →  │    DATA     │ ⇄  │    EMPTY    │    │    ERROR    │
│  (skeleton) │    │   (table)   │    │ (illustrate)│    │ (retry CTA) │
└─────────────┘    └─────────────┘    └─────────────┘    └─────────────┘
```

Each has a canonical component pattern.

---

## Loading State

### When
- First-time data fetch (no cached data)
- Page mounts before data ready

### Pattern
- **Skeleton** matches the shape of the data UI (not a spinner)
- Same height/width as final content (no layout shift)
- Subtle pulse animation
- Show after 100ms (skip skeleton if data <100ms — flash is worse than instant)

```typescript
export function XTableSkeleton({ rows = 5 }: { rows?: number }) {
  return (
    <div role="status" aria-label="Loading">
      {Array.from({ length: rows }).map((_, i) => (
        <div key={i} className="flex gap-4 py-3 border-b">
          <div className="h-4 w-32 bg-gray-200 rounded animate-pulse" />
          <div className="h-4 w-24 bg-gray-200 rounded animate-pulse" />
          <div className="h-4 w-16 bg-gray-200 rounded animate-pulse" />
        </div>
      ))}
      <span className="sr-only">Loading…</span>
    </div>
  );
}
```

### Spinner (rare cases)
- Use for: button pending state, inline refresh, modal loading
- NOT for: page-level loading (use skeleton)

---

## Empty State

### When
- Query succeeded, result has zero items
- Distinguish "truly empty" vs "no results from filter"

### Pattern
- Illustration (or icon) — friendly, on-brand
- Heading: what's empty
- Description: why / what to do next
- Primary CTA: the most likely next action

```typescript
export function XEmptyState({ filtered }: { filtered: boolean }) {
  const { t } = useTranslation('x');
  if (filtered) {
    return (
      <EmptyState
        icon={<SearchX className="w-12 h-12 text-gray-400" />}
        title={t('empty.filtered.title', 'No results')}
        description={t('empty.filtered.description', 'Try a different search or clear filters.')}
        action={<Button variant="outline" onClick={clearFilters}>{t('empty.filtered.clear', 'Clear filters')}</Button>}
      />
    );
  }
  return (
    <EmptyState
      icon={<FilePlus className="w-12 h-12 text-gray-400" />}
      title={t('empty.title', 'No X yet')}
      description={t('empty.description', 'Create your first X to get started.')}
      action={<Button asChild><Link to="/app/x/new">{t('empty.create', 'Create X')}</Link></Button>}
    />
  );
}
```

### Anti-pattern
- Showing "No data" alone — gives users nothing to do
- Same empty state for filtered vs truly-empty — confusing

---

## Error State

### When
- Query failed (network, server, parsing)
- Catch boundary in a feature triggered

### Pattern
- Card with:
  - Icon (warning, not danger — danger is for destructive actions)
  - Title: short ("Couldn't load")
  - Description: humanized error
  - Retry CTA (if retryable)
  - Request ID (small, for support)
  - "Go back" or "Go home" if non-retryable

```typescript
export function ErrorCard({ title, message, onRetry, requestId }: ErrorCardProps) {
  const { t } = useTranslation('common');
  return (
    <div className="rounded-lg border border-amber-200 bg-amber-50 p-6 text-center">
      <AlertTriangle className="w-10 h-10 mx-auto text-amber-600" />
      <h3 className="mt-3 font-semibold">{title}</h3>
      <p className="mt-1 text-sm text-gray-700">{message}</p>
      {onRetry && (
        <Button variant="outline" className="mt-4" onClick={onRetry}>
          {t('errors.retry', 'Try again')}
        </Button>
      )}
      {requestId && (
        <p className="mt-3 text-xs text-gray-500">Reference: {requestId}</p>
      )}
    </div>
  );
}
```

---

## Data State

### When
- Query succeeded, items >0

### Patterns
- Table for tabular data
- Cards for mixed content
- Grid for image-first
- Don't render the empty/error/loading shell inside; those are sibling states

---

## Refetching State (subtle)

When data exists but a new fetch is in-flight (pagination, filter change, background refresh):

- Keep showing the old data (don't show skeleton)
- Subtle indicator: small spinner top-right, or progress bar at top of page
- Button click → button shows spinner; data area doesn't flash

This is what `keepPreviousData` in TanStack Query gives you.

---

## The Decision Tree

```
isLoading (no data yet)
  └─→ <Skeleton />
isError
  └─→ <ErrorCard onRetry={refetch} />
data exists
  ├─→ data.length === 0
  │     └─→ <EmptyState filtered={hasFilters} />
  └─→ data.length > 0
        └─→ <Table /> (+ subtle refetch indicator if isFetching)
```

---

## Per-Field Loading States

Some forms have async-loaded options (e.g., a select that fetches users).

```typescript
<CommonSelect
  options={users}
  isLoading={isLoadingUsers}
  placeholder={isLoadingUsers ? 'Loading users…' : 'Select user'}
  disabled={isLoadingUsers}
/>
```

---

## Modal Loading

When a modal needs to fetch data on open:

- Show modal frame immediately (don't wait)
- Inside modal: skeleton OR centered spinner with label
- Don't gate the "Close" button on loading

---

## Button States

Every button has FOUR states. Each must be styled:

| State | Visual |
|---|---|
| Idle | Default |
| Hover | Subtle elevation/bg shift |
| Active (pressed) | Subtle inset/scale |
| Disabled | Reduced opacity, no pointer-events |
| Pending (loading) | Spinner + "Loading…" or "Saving…" |

```typescript
<Button disabled={isPending}>
  {isPending && <Loader2 className="w-4 h-4 animate-spin mr-2" />}
  {isPending ? 'Saving…' : 'Save'}
</Button>
```

---

## Checklist

- [ ] Every data-bound UI handles all 4 states explicitly
- [ ] Loading uses skeleton matching final shape (not spinner)
- [ ] Empty distinguishes truly-empty vs filtered-empty
- [ ] Empty state has CTA (do X, clear filters)
- [ ] Error state has retry button
- [ ] Error state shows requestId
- [ ] Refetching uses `keepPreviousData` (no skeleton flash)
- [ ] Skeleton respects `prefers-reduced-motion`
- [ ] Skeleton/empty/error all have `role` and labels for screen readers
- [ ] Button pending state shown for any mutation
- [ ] No layout shift between states (same height/width)
- [ ] No flash for <100ms loads (skip skeleton)

---

## Pitfalls

- **Spinners instead of skeletons** → layout shift, no shape preview, lower perceived performance
- **Same empty state regardless of filter** → "It says no data but I see data above" confusion
- **Empty state with no CTA** → user staring at nothing, gives up
- **Error without retry** → forces page reload, loses state
- **No refetching indicator at all** → users wonder if filter applied
- **Loading state with different height than data** → page jumps when data arrives
- **Skeleton animation that ignores reduced-motion** → accessibility miss

---

## Related Patterns

- `02-list-page.md` — the canonical orchestration of these states
- `05-error-handling.md` — error UX
- `10-accessibility.md` — state announcements

---

## Last Updated

YYYY-MM-DD — by `<project>`
