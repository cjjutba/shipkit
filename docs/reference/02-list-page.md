# 02 — List Page Pattern

> Reference pattern for entity list/index views. Used for every listing of entities.

**Pattern family:** List / index view
**Reference module (filled per project):** `<<MODULE_NAME>>`

---

## Purpose

Canonical pattern for displaying collections: data fetching, URL state, pagination, filtering, sorting, search, skeleton, empty/error states, row actions.

---

## The Pattern (canonical)

```
┌────────────────────────────────────────────────────────────────┐
│  Route                /app/<entities>                          │
│       ↓                                                        │
│  URL state hook       useXListSearchParams()                   │
│       │   - Sync search/filter/sort/page to URL                │
│       │   - Restored on back/forward, shareable links          │
│       ↓                                                        │
│  Page                 pages/<entity>/XListPage.tsx             │
│       │   - PageLayout + header (title, "+ Create" CTA)        │
│       │   - <XFilters /> bound to URL state                    │
│       │   - <XTable /> bound to data                           │
│       │   - <XEmptyState /> if no results                      │
│       ↓                                                        │
│  Data hook            useXList(params)                         │
│       │   - useQuery wrapping service.getAll(params)           │
│       │   - keepPreviousData for smooth pagination             │
│       │   - 5s staleTime by default                            │
│       ↓                                                        │
│  Service              services/xService.ts                     │
│       │   - apiClient.get('/api/v1/xs', { params })            │
│       │   - Returns { data, meta: { total, page, pageSize } }  │
│       ↓                                                        │
│  Render decision      Loading → skeleton; Error → error card;  │
│                       Empty → empty state; Data → table        │
└────────────────────────────────────────────────────────────────┘
```

### Canonical Code

```typescript
// features/<entity>/hooks/useXListSearchParams.ts
import { useSearchParams } from 'react-router-dom';
import { z } from 'zod';

const schema = z.object({
  q: z.string().optional(),
  status: z.enum(['DRAFT', 'ACTIVE', 'ARCHIVED']).optional(),
  sort: z.enum(['name', 'createdAt', 'updatedAt']).default('createdAt'),
  order: z.enum(['asc', 'desc']).default('desc'),
  page: z.coerce.number().int().min(1).default(1),
  pageSize: z.coerce.number().int().min(10).max(100).default(20),
});
export type XListParams = z.infer<typeof schema>;

export function useXListSearchParams() {
  const [searchParams, setSearchParams] = useSearchParams();
  const parsed = schema.parse(Object.fromEntries(searchParams));

  const update = (patch: Partial<XListParams>) => {
    const next = { ...parsed, ...patch };
    // Reset page on filter change
    if ('q' in patch || 'status' in patch) next.page = 1;
    const sp = new URLSearchParams();
    Object.entries(next).forEach(([k, v]) => {
      if (v !== undefined && v !== '') sp.set(k, String(v));
    });
    setSearchParams(sp);
  };

  return { params: parsed, update };
}
```

```typescript
// features/<entity>/hooks/useXList.ts
import { keepPreviousData, useQuery } from '@tanstack/react-query';
import { xService } from '@/services/xService';
import type { XListParams } from './useXListSearchParams';

export function useXList(params: XListParams) {
  return useQuery({
    queryKey: ['x', 'list', params],
    queryFn: () => xService.getAll(params),
    placeholderData: keepPreviousData,
    staleTime: 5_000,
  });
}
```

```typescript
// pages/<entity>/XListPage.tsx
export function XListPage() {
  const { t } = useTranslation('<ns>');
  const { params, update } = useXListSearchParams();
  const { data, isLoading, isError, error, refetch, isFetching } = useXList(params);

  return (
    <PageLayout
      title={t('x.list.title', 'X')}
      actions={
        <Button asChild>
          <Link to="/app/x/new">{t('x.list.create', 'Create X')}</Link>
        </Button>
      }
    >
      <XFilters params={params} onChange={update} />

      {isLoading && <XTableSkeleton />}
      {isError && <ErrorCard error={error} onRetry={refetch} />}
      {data && data.data.length === 0 && <XEmptyState filtered={!!params.q} />}
      {data && data.data.length > 0 && (
        <>
          <XTable
            items={data.data}
            params={params}
            onSortChange={(sort, order) => update({ sort, order })}
            isRefetching={isFetching}
          />
          <Pagination
            page={params.page}
            pageSize={params.pageSize}
            total={data.meta.total}
            onChange={(page) => update({ page })}
          />
        </>
      )}
    </PageLayout>
  );
}
```

---

## Why This Pattern

- **URL = source of truth** — shareable links, back/forward works, refresh preserves state, no "I lost my filters."
- **keepPreviousData** — pagination/filter changes don't show skeleton; old data stays visible during refetch. Massive UX win.
- **Schema-validated URL params** — typos in URL don't crash; defaults kick in.
- **Single hook owns data** — components consume; they don't fetch.
- **Distinct UI states** — loading ≠ empty ≠ error ≠ data. Each gets its own component.

---

## Alternatives Considered

| Alternative | Why rejected |
|---|---|
| State in component | Lost on refresh, no sharing, breaks back button |
| Pure server-rendered pagination | Loses SPA feel; fine for SSR-first apps (see Next.js variant) |
| Infinite scroll for everything | Breaks ctrl+F, no "page N", harder accessibility — only use when natural (feed) |
| Client-side filtering | Doesn't scale beyond ~500 items; use server filtering |
| Re-fetch on every keystroke | DOS your API; debounce the search input (300ms) |

---

## Checklist (apply to every list page)

- [ ] All filter/sort/page state in URL via `useSearchParams`
- [ ] URL schema validated with Zod
- [ ] Page resets to 1 on filter change
- [ ] `keepPreviousData` enabled
- [ ] Skeleton on initial load (`isLoading`)
- [ ] Error card with retry button on error
- [ ] Empty state distinguishes "no data" vs "no results for filter"
- [ ] Filtered-empty offers "Clear filters" button
- [ ] Search input debounced (300ms)
- [ ] Sort indicators in table headers
- [ ] Pagination component (page, page size, total)
- [ ] Row actions accessible from keyboard (not hover-only)
- [ ] Bulk actions, if any, via dedicated bulk-mode (see `13-bulk-operations.md`)
- [ ] Mobile-responsive (cards on mobile if table doesn't fit)
- [ ] "+ Create" CTA in page header
- [ ] Refetching state visible but not jarring (subtle spinner, not skeleton)
- [ ] `<title>` updates per the current page state (optional but polished)
- [ ] Stable row keys (use server ID, NOT array index)

---

## Pitfalls

- **Using `data` directly without checking states** → flash of empty / error / undefined. Always handle states explicitly.
- **Forgetting `keepPreviousData`** → skeleton flashes on every pagination click. Awful.
- **Server returns total in different shape per endpoint** → standardize early (`meta.total`).
- **Resetting page on every URL change** → resets when sorting too. Only reset on filter changes.
- **Search not debounced** → typing "hello" fires 5 API calls. Debounce.
- **Sort default mismatches server default** → first page differs from "click sort once". Match defaults.

---

## Related Patterns

- `04-mutations.md` — row actions trigger mutations
- `05-error-handling.md` — error card behavior
- `06-states.md` — skeleton / empty / error component design
- `12-search.md` — when search is a major feature (separate doc)
- `13-bulk-operations.md` — when bulk actions exist

---

## Last Updated

YYYY-MM-DD — by `<project>`
