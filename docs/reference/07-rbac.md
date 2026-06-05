# 07 — RBAC / Permissions

> Role-based access control: where checks live, how they're enforced, what users see when denied.

**Pattern family:** Authorization

---

## Purpose

Defense in depth: permission checks at the database, API, route, and UI layers. Same check, four enforcement points. If any one is bypassed, the others catch it.

---

## The Layered Model

```
┌──────────────────────────────────────────────────────────────┐
│ Layer 4 — UI       Hide/disable controls user can't use      │
│                    (UX, not security)                        │
├──────────────────────────────────────────────────────────────┤
│ Layer 3 — Route    Block routes user can't access            │
│                    (UX + first line of defense)              │
├──────────────────────────────────────────────────────────────┤
│ Layer 2 — API      Reject requests user can't make           │
│                    (THE security boundary)                   │
├──────────────────────────────────────────────────────────────┤
│ Layer 1 — Data     Scope queries to what user owns           │
│                    (defense if API guard is wrong)           │
└──────────────────────────────────────────────────────────────┘
```

**Layer 2 is the security boundary. Everything else is UX or defense in depth.** Never trust the frontend.

---

## The Model

```typescript
type Role = 'ADMIN' | 'MANAGER' | 'MEMBER' | 'VIEWER';

type Permission =
  | 'x:read' | 'x:create' | 'x:update' | 'x:delete'
  | 'x:bulk' | 'x:export'
  | 'team:manage' | 'billing:manage';

const rolePermissions: Record<Role, Permission[]> = {
  ADMIN: ['x:read', 'x:create', 'x:update', 'x:delete', 'x:bulk', 'x:export', 'team:manage', 'billing:manage'],
  MANAGER: ['x:read', 'x:create', 'x:update', 'x:delete', 'x:bulk', 'x:export'],
  MEMBER: ['x:read', 'x:create', 'x:update'],
  VIEWER: ['x:read'],
};
```

Stored in code (above), NOT in DB, unless you genuinely need per-tenant custom roles. Code = type-safe, reviewable, easy to test.

---

## Layer 1 — Data Layer Scoping

EVERY query for a tenant-scoped resource MUST include the tenant filter. No exceptions.

```typescript
// services/xService.ts (backend)
async getX(id: string, user: AuthUser) {
  return db.x.findFirstOrThrow({
    where: { id, organizationId: user.organizationId },
  });
}
```

Make the helper that enforces this hard to bypass:

```typescript
// db/scoped.ts
export function scopedDb(user: AuthUser) {
  return {
    x: {
      findById: (id: string) => db.x.findFirstOrThrow({
        where: { id, organizationId: user.organizationId },
      }),
      findMany: (where: Where) => db.x.findMany({
        where: { ...where, organizationId: user.organizationId },
      }),
    },
  };
}
```

Now `scopedDb(user).x.findById(id)` is impossible to call wrong.

---

## Layer 2 — API Guards (the security boundary)

Every protected endpoint declares its required permission. Framework guards enforce.

### NestJS example

```typescript
@Controller('api/v1/x')
@UseGuards(JwtAuthGuard, PermissionsGuard)
export class XController {
  @Get(':id')
  @RequirePermissions('x:read')
  findOne(@Param('id') id: string, @CurrentUser() user: AuthUser) {
    return this.service.findOne(id, user);
  }

  @Patch(':id')
  @RequirePermissions('x:update')
  update(@Param('id') id: string, @Body() dto: UpdateXDto, @CurrentUser() user: AuthUser) {
    return this.service.update(id, dto, user);
  }

  @Delete(':id')
  @RequirePermissions('x:delete')
  remove(@Param('id') id: string, @CurrentUser() user: AuthUser) {
    return this.service.remove(id, user);
  }
}
```

### Hono example

```typescript
xRoutes.get('/:id',
  requireAuth,
  requirePermission('x:read'),
  async (c) => {
    const user = c.get('user');
    const x = await scopedDb(user).x.findById(c.req.param('id'));
    return c.json({ data: x });
  }
);
```

### Resource ownership checks

Permission alone isn't enough; the user must also own/have-access-to THIS specific resource. The data scoping (Layer 1) usually catches it, but add an explicit check when scoping doesn't apply:

```typescript
async update(id: string, dto: UpdateXDto, user: AuthUser) {
  const x = await scopedDb(user).x.findById(id); // throws if not in org
  if (x.assigneeId !== user.id && !user.permissions.includes('x:manage_others')) {
    throw new ForbiddenException();
  }
  return db.x.update({ where: { id }, data: dto });
}
```

---

## Layer 3 — Route Guards (UX + defense)

Block routes the user can't access. Show a friendly "Access denied" page.

```typescript
// app/RequirePermission.tsx
export function RequirePermission({ permission, children }: Props) {
  const { user } = useAuth();
  if (!user) return <Navigate to="/login" replace />;
  if (!hasPermission(user, permission)) return <AccessDeniedPage />;
  return <>{children}</>;
}

// Routes
<Route path="/app/team" element={
  <RequirePermission permission="team:manage">
    <TeamPage />
  </RequirePermission>
} />
```

The `AccessDeniedPage` shows the user WHY they can't access and what to do (e.g., "Ask your admin to grant access").

---

## Layer 4 — UI (hide/disable controls)

If the user can't do something, don't show the button (or show it disabled with tooltip).

```typescript
// hooks/usePermission.ts
export function usePermission(permission: Permission): boolean {
  const { user } = useAuth();
  return user ? hasPermission(user, permission) : false;
}

// In a component:
const canDelete = usePermission('x:delete');

{canDelete && (
  <Button variant="destructive" onClick={onDelete}>Delete</Button>
)}

// OR disabled with explanation:
<Button
  variant="destructive"
  disabled={!canDelete}
  title={canDelete ? undefined : "You don't have permission to delete"}
>
  Delete
</Button>
```

**The UI hides controls for UX, not security.** A user who modifies the DOM still hits the API guard. Layer 2 is the boundary.

---

## The Permission Helper

ONE function, used everywhere.

```typescript
// lib/permissions.ts
export function hasPermission(user: AuthUser, permission: Permission): boolean {
  return user.permissions.includes(permission);
}

export function hasAnyPermission(user: AuthUser, ...perms: Permission[]): boolean {
  return perms.some((p) => user.permissions.includes(p));
}

export function hasAllPermissions(user: AuthUser, ...perms: Permission[]): boolean {
  return perms.every((p) => user.permissions.includes(p));
}
```

`user.permissions` is derived from `user.role` server-side and included in the JWT or session — never recomputed client-side from arbitrary data.

---

## Permission Denied UX

What the user sees when denied:

| Denial point | UX |
|---|---|
| Layer 4 (UI) | Button hidden OR disabled with tooltip explaining |
| Layer 3 (route) | Friendly `<AccessDeniedPage />` with "request access" CTA |
| Layer 2 (API, while UI thought they had access) | Toast: "You don't have permission" + log to Sentry (UI/API drift bug) |

When you see Layer 2 firing without Layer 3/4 stopping it = there's a permissions bug. Fix the drift.

---

## Multi-Tenancy Notes

In multi-tenant apps (SaaS), permission alone isn't enough. Every check is `permission AND tenant`. The Layer 1 helper (`scopedDb`) handles tenant; the permission helper handles role. Never one without the other.

---

## Checklist

- [ ] Permissions defined in code as TypeScript union (not strings)
- [ ] Role→Permission map in code, type-safe
- [ ] Backend: every protected endpoint has `@RequirePermissions(...)`
- [ ] Backend: tenant scoping via `scopedDb(user)` or equivalent
- [ ] Backend: resource ownership checked where scoping doesn't apply
- [ ] Frontend: route guards for permission-gated pages
- [ ] Frontend: friendly Access Denied page (not just blank)
- [ ] Frontend: UI hides/disables controls user can't use
- [ ] `usePermission(p)` hook used everywhere (no inline checks)
- [ ] JWT/session includes `permissions` array (or `role` if computed client-side from role-permission map)
- [ ] No permission logic in components (use hook)
- [ ] Tests: permission denied returns 403, not 500
- [ ] Tests: cross-tenant access returns 404 (not 403, leaks existence)
- [ ] Audit log entries include `userId`, `permission`, `granted/denied`

---

## Pitfalls

- **Layer 4 only** ("I hid the button") → user crafts the API call directly, succeeds. Always also have Layer 2.
- **Tenant filter missed on ONE query** → cross-tenant data leak. `scopedDb` helper prevents.
- **Permissions string-typed** → typos compile, fail silently at runtime. Use TS union.
- **Role checked client-side from arbitrary data** → user spoofs role in localStorage. Permissions come from server-issued JWT only.
- **403 returned for cross-tenant resource** → leaks that the resource exists. Return 404 for both "not found" and "not your tenant".
- **No audit log** → can't answer "who deleted X". Log every sensitive action.

---

## Related Patterns

- `05-error-handling.md` — 403 handling
- `09-tests.md` — permission test patterns

---

## Last Updated

YYYY-MM-DD — by `<project>`
