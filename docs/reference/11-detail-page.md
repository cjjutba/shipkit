# 11 — Detail Page Pattern

> Reference pattern for entity detail views: `/app/<entity>/[id]`.

**Pattern family:** Detail / view single entity

---

## Purpose

The canonical pattern for showing a single entity in depth, with related data, actions, and edit affordances.

---

## The Pattern

```
┌──────────────────────────────────────────────────────┐
│  Route             /app/x/[id]                       │
│  Data hook         useX(id)                          │
│  Loading           Skeleton with same layout shape   │
│  Error 404         <NotFoundPage entity="X" />       │
│  Error other       <ErrorCard onRetry={refetch} />   │
│  Data              Header / metadata / tabs / actions│
└──────────────────────────────────────────────────────┘
```

### Canonical Code

```typescript
// pages/x/XDetailPage.tsx
export function XDetailPage() {
  const { id } = useParams<{ id: string }>();
  const { data: x, isLoading, isError, error, refetch } = useX(id!);

  if (isLoading) return <XDetailSkeleton />;
  if (isError && error instanceof ApiError && error.status === 404) {
    return <NotFoundPage title="X not found" backHref="/app/x" />;
  }
  if (isError) return <ErrorCard error={error} onRetry={refetch} />;
  if (!x) return null; // shouldn't happen, but TS

  return (
    <PageLayout
      title={x.name}
      breadcrumbs={[{ label: 'X', href: '/app/x' }, { label: x.name }]}
      actions={<XActions x={x} />}
    >
      <XDetailHeader x={x} />
      <Tabs defaultValue="overview">
        <TabsList>
          <TabsTrigger value="overview">Overview</TabsTrigger>
          <TabsTrigger value="activity">Activity</TabsTrigger>
          <TabsTrigger value="settings">Settings</TabsTrigger>
        </TabsList>
        <TabsContent value="overview"><XOverview x={x} /></TabsContent>
        <TabsContent value="activity"><XActivity xId={x.id} /></TabsContent>
        <TabsContent value="settings"><XSettings x={x} /></TabsContent>
      </Tabs>
    </PageLayout>
  );
}
```

---

## Tabs vs. Single Scroll

| Use tabs when | Use scroll when |
|---|---|
| Sections are independently useful | Sections need to be seen together |
| User typically focuses on one section at a time | Document-style content |
| Tabs >3 with substantial content each | <3 sections |

Tabs sync state to URL: `?tab=activity` so back button + sharing work.

---

## Edit Affordances

Two patterns:

**Inline edit** (preferred for single-field changes)
- Click to edit, blur to save (or Cmd+Enter)
- Pending state on the field itself
- Optimistic update

**Edit dialog** (for forms with multiple fields)
- Trigger from a menu or "Edit" button
- Pre-fill from current data
- Same form pattern as create (`03-forms.md`)

---

## Related Data

Detail pages often show related collections. Each gets its own query + its own states.

```typescript
const { data: x } = useX(id);
const { data: comments } = useComments({ xId: id }); // separate query
const { data: activity } = useActivity({ xId: id });  // separate query
```

Don't bundle into one massive `useX(id, { include: ['comments', 'activity'] })` — too much overfetching, harder to cache.

---

## Checklist

- [ ] Route `/app/<entity>/[id]`
- [ ] Loading skeleton matches data shape
- [ ] 404 → friendly NotFoundPage with back link
- [ ] Other errors → ErrorCard with retry
- [ ] Breadcrumb back to list
- [ ] Actions in page header (Edit, Delete, etc.)
- [ ] Permission-gated actions hidden/disabled per `07-rbac.md`
- [ ] Tabs (if used) sync to URL
- [ ] Related data in separate queries
- [ ] Optimistic updates on inline edits
- [ ] Toast on successful actions
- [ ] Delete shows confirmation
- [ ] Page title = entity name

---

## Pitfalls

- **Single huge query that includes everything** → slow, hard to invalidate selectively
- **No 404 handling** → cryptic error or blank page on bad URL
- **Tabs without URL sync** → back button breaks
- **No skeleton, just blank** → flash of empty page
- **Edit-in-place without pending state** → user thinks change saved when it hasn't

---

## Last Updated

YYYY-MM-DD — by `<project>`
