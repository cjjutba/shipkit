# 12 — Search Pattern

> Search beyond a single list filter: full-text, multi-entity, suggestions, keyboard-driven.

**Pattern family:** Search

---

## Purpose

When search is a primary interaction (not just a list filter), establish a consistent pattern across the app: command palette, autocomplete, search results page, keyboard shortcuts.

---

## The Three Search Surfaces

### 1. List filter (covered by `02-list-page.md`)
Within a list page, filter by text. Debounced input, scoped to that list.

### 2. Command palette (Cmd+K)
Global, multi-entity, keyboard-first. Find anything, navigate fast.

### 3. Search results page (`/search?q=...`)
Full-text across entities with facets, sorting, pagination.

---

## Command Palette (Cmd+K)

The single most useful search pattern for power users. Use `cmdk` or build on Radix Dialog.

```typescript
// components/CommandPalette.tsx
import { Command } from 'cmdk';

export function CommandPalette() {
  const [open, setOpen] = useState(false);
  const [query, setQuery] = useState('');
  const { data: results } = useSearchSuggestions(query, { enabled: query.length > 1 });
  const navigate = useNavigate();

  useEffect(() => {
    const down = (e: KeyboardEvent) => {
      if ((e.metaKey || e.ctrlKey) && e.key === 'k') {
        e.preventDefault();
        setOpen((o) => !o);
      }
    };
    document.addEventListener('keydown', down);
    return () => document.removeEventListener('keydown', down);
  }, []);

  return (
    <Command.Dialog open={open} onOpenChange={setOpen} label="Global search">
      <Command.Input value={query} onValueChange={setQuery} placeholder="Search…" />
      <Command.List>
        <Command.Empty>No results</Command.Empty>

        <Command.Group heading="Actions">
          <Command.Item onSelect={() => navigate('/app/x/new')}>Create X</Command.Item>
          <Command.Item onSelect={() => navigate('/app/settings')}>Open settings</Command.Item>
        </Command.Group>

        {results?.x.length > 0 && (
          <Command.Group heading="X">
            {results.x.map((x) => (
              <Command.Item key={x.id} onSelect={() => { navigate(`/app/x/${x.id}`); setOpen(false); }}>
                {x.name}
              </Command.Item>
            ))}
          </Command.Group>
        )}

        {results?.users.length > 0 && (
          <Command.Group heading="People">
            {results.users.map((u) => (
              <Command.Item key={u.id} onSelect={() => navigate(`/app/users/${u.id}`)}>
                {u.name} <span className="text-gray-500">{u.email}</span>
              </Command.Item>
            ))}
          </Command.Group>
        )}
      </Command.List>
    </Command.Dialog>
  );
}
```

---

## Search Results Page

```typescript
// pages/search/SearchPage.tsx
export function SearchPage() {
  const { params, update } = useSearchSearchParams(); // q, entity, page
  const { data, isLoading } = useSearchResults(params);

  return (
    <PageLayout title={`Results for "${params.q}"`}>
      <SearchInput value={params.q} onChange={(q) => update({ q, page: 1 })} />
      <EntityFacets selected={params.entity} onChange={(entity) => update({ entity, page: 1 })} />

      {/* states */}
      {/* paginated results */}
    </PageLayout>
  );
}
```

---

## Backend Search Strategy

| Approach | When | Pros | Cons |
|---|---|---|---|
| Postgres `ILIKE` | <10k rows, simple text | Zero infra, works today | Slow at scale, no ranking |
| Postgres full-text (`tsvector`) | <1M rows, modest needs | Built into DB, ranks results | Indexing overhead, no fuzzy out of box |
| Meilisearch | Most apps that outgrow Postgres FT | Fast, typo-tolerant, faceting | Separate infra |
| Typesense | Like Meili, alternative | Fast, good DX | Separate infra |
| Algolia | If money is no object | Polished, instant | Costly at scale |

**Default for Shipkit: Postgres FT for the first 100k records, then Meilisearch.**

---

## Postgres Full-Text Example

```sql
-- Migration
ALTER TABLE x ADD COLUMN search_vector tsvector
  GENERATED ALWAYS AS (
    setweight(to_tsvector('english', coalesce(name, '')), 'A') ||
    setweight(to_tsvector('english', coalesce(description, '')), 'B')
  ) STORED;

CREATE INDEX idx_x_search_vector ON x USING GIN (search_vector);
```

```typescript
// Search query
const results = await db.$queryRaw`
  SELECT id, name, ts_rank(search_vector, query) AS rank
  FROM x, websearch_to_tsquery('english', ${q}) query
  WHERE search_vector @@ query
    AND organization_id = ${user.organizationId}
  ORDER BY rank DESC
  LIMIT 20
`;
```

---

## UX Patterns

### Debounce search input
300ms is the sweet spot. <200ms = too many requests. >500ms = feels laggy.

```typescript
const debouncedQuery = useDebounce(query, 300);
const { data } = useSearchResults({ q: debouncedQuery });
```

### Show recent searches
When input is empty, show last 5 searches.

### Highlight matches
Bold the query within results.

```typescript
function highlight(text: string, query: string) {
  if (!query) return text;
  const parts = text.split(new RegExp(`(${escapeRegExp(query)})`, 'gi'));
  return parts.map((p, i) =>
    p.toLowerCase() === query.toLowerCase() ? <mark key={i}>{p}</mark> : p
  );
}
```

### Keyboard navigation in results
- `↓` `↑` to move between results
- `Enter` to select
- `Esc` to close (in palette)

`cmdk` handles this for you.

---

## Performance

- Cache suggestions in TanStack Query with short staleTime (5s)
- Cancel in-flight requests when query changes (TanStack does this automatically with proper queryKeys)
- Limit results per group in command palette (5-10 max per entity)

---

## Checklist

- [ ] Search input debounced (300ms)
- [ ] Command palette opens with Cmd+K / Ctrl+K
- [ ] Results grouped by entity type
- [ ] Empty state when no results
- [ ] Loading state shown
- [ ] Match highlighting in results
- [ ] Keyboard navigation works (arrows, enter, esc)
- [ ] Search permissions respected (don't show results user can't access)
- [ ] Recent searches saved (localStorage, last 5)
- [ ] Backend uses FT index, not naive `ILIKE` (if results >10k)
- [ ] Results scoped to user's organization

---

## Pitfalls

- **No debounce** → API hammered, costs money, throttled
- **Showing results user can't access** → confusing 403 on click
- **Naive `LIKE '%q%'`** → table scan, slow at scale
- **No keyboard navigation in palette** → defeats purpose
- **No empty state** → blank dropdown looks broken
- **Different search behavior per page** → users confused
- **No cancel of stale requests** → results flicker between old and new

---

## Last Updated

YYYY-MM-DD — by `<project>`
