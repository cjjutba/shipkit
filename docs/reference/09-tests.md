# 09 — Test Patterns

> What to test at each layer, how to structure tests, naming conventions, mocking strategy.

**Pattern family:** Testing

---

## Purpose

A test pyramid that catches real bugs without slowing development. Unit + integration + e2e, each with a defined scope.

---

## The Pyramid

```
                    ╱─ E2E (10%) ─╲          Playwright / Maestro
                   ╱  Critical    ╲          Slow, expensive,
                  ╱  user flows    ╲         high confidence
                 ╱──────────────────╲
                ╱  Integration (30%) ╲       Vitest + supertest
               ╱   API + DB           ╲      Medium speed,
              ╱    Service contracts   ╲     real DB
             ╱──────────────────────────╲
            ╱     Unit (60%)             ╲   Vitest
           ╱      Utils, hooks,           ╲  Fast, isolated
          ╱       components, services     ╲ Most tests live here
         ╱──────────────────────────────────╲
```

**The numbers are vibes, not rules.** What matters: most code paths covered by fast tests; critical flows covered by e2e.

---

## What Each Layer Tests

### Unit (Vitest)

| Test | Example |
|---|---|
| Pure functions | `humanizeError`, formatters, validators |
| Custom hooks | `useDebounce`, `usePermission` |
| Reducers / state logic | Zustand store actions |
| Components in isolation | `<EmptyState />` renders correctly with props |
| Service methods (mocked HTTP) | `xService.create` posts the right body |

**Don't test:**
- Framework internals (RHF works; trust it)
- 3rd-party libraries
- Things that are pure JS pass-throughs

### Integration (Vitest + supertest, or Jest equivalent)

| Test | Example |
|---|---|
| API endpoints with real DB | `POST /api/v1/x` creates row, returns 201, applies tenant scope |
| Permission enforcement | `PATCH /api/v1/x/:id` as VIEWER → 403 |
| Validation rejection | `POST` with missing field → 422 + error shape |
| Cross-tenant isolation | User A can't read User B's resources → 404 |
| Database constraints | Unique violations → 409 |
| Auth flow | login → token → protected endpoint works |

**Run against a real Postgres** (test container or fresh schema per run). No mocking the DB — the bugs are at the boundary.

### E2E (Playwright)

| Test | Example |
|---|---|
| Signup → onboarding → first action | New user can self-serve |
| Login → main happy path of one core flow | Existing user can do their job |
| Critical destructive flow (delete) | Confirms work, cancels work |
| Payment flow | (if applicable) Stripe test mode end-to-end |

**Keep e2e count low and stable.** Each e2e is expensive. 5-10 e2e for an MVP is plenty.

---

## File Layout

```
features/x/
├── XListPage.tsx
├── XListPage.test.tsx           # component unit test
├── hooks/
│   ├── useXList.ts
│   └── useXList.test.ts         # hook test
├── schemas.ts
└── schemas.test.ts              # zod schema tests

services/
├── xService.ts
└── xService.test.ts             # service with mocked HTTP

tests/integration/
└── x.test.ts                    # API + DB

tests/e2e/
└── x-create-flow.spec.ts        # full browser flow
```

Test files live NEXT TO the file they test. E2E and integration in a top-level `tests/` folder.

---

## Naming

```
describe('XListPage', () => {
  describe('when data is loading', () => {
    it('shows skeleton', () => {...});
  });

  describe('when data is empty', () => {
    it('shows empty state with create CTA', () => {...});
    it('shows filtered empty state when filter is active', () => {...});
  });

  describe('when data exists', () => {
    it('renders rows', () => {...});
    it('navigates to detail on row click', () => {...});
  });

  describe('when fetch fails', () => {
    it('shows error card with retry', () => {...});
    it('retries when user clicks retry', async () => {...});
  });
});
```

Structure: `describe(subject) → describe(context) → it(behavior)`.

---

## Test Data

### Factories (recommended)

```typescript
// tests/factories/x.factory.ts
export function makeX(overrides: Partial<X> = {}): X {
  return {
    id: faker.string.uuid(),
    name: faker.lorem.words(3),
    status: 'ACTIVE',
    createdAt: new Date().toISOString(),
    organizationId: 'org_test',
    ...overrides,
  };
}
```

Use in every test that needs X. Don't hand-construct objects per test.

### DB seeding (integration)

```typescript
// tests/integration/setup.ts
beforeEach(async () => {
  await truncate(['x', 'organization', 'user']);
  await db.organization.create({ data: { id: 'org_test', name: 'Test' } });
  await db.user.create({ data: { id: 'user_test', organizationId: 'org_test', role: 'ADMIN' }});
});
```

Truncate, seed minimal data, run test. Each test owns its data.

---

## Mocking Strategy

| Layer | Mock | Don't Mock |
|---|---|---|
| Unit | HTTP, time, RNG | The function under test |
| Component | TanStack Query (mock results), router (memory), i18n (passthrough) | React, DOM |
| Service | HTTP client (MSW or axios mock) | Your service logic |
| Integration | External APIs (Stripe, email) via MSW | Your DB, your API |
| E2E | Mock 3rd parties at network level | Anything you own |

**MSW (Mock Service Worker)** is the right tool for HTTP mocking — works in tests AND in dev for offline work.

---

## Component Testing Patterns

```typescript
// Render with all needed providers
function renderWithProviders(ui: React.ReactElement, options?: { route?: string }) {
  const queryClient = new QueryClient({ defaultOptions: { queries: { retry: false }}});
  return render(
    <QueryClientProvider client={queryClient}>
      <MemoryRouter initialEntries={[options?.route ?? '/']}>
        <ToastProvider>{ui}</ToastProvider>
      </MemoryRouter>
    </QueryClientProvider>
  );
}

// Use in tests
it('shows empty state when no x exist', async () => {
  server.use(http.get('/api/v1/x', () => HttpResponse.json({ data: [], meta: { total: 0 } })));
  renderWithProviders(<XListPage />);
  expect(await screen.findByText(/no x yet/i)).toBeInTheDocument();
});
```

---

## E2E Patterns (Playwright)

```typescript
import { test, expect } from '@playwright/test';

test.describe('Create X flow', () => {
  test.beforeEach(async ({ page }) => {
    await loginAs(page, 'user@example.com');
  });

  test('creates an X and navigates to detail', async ({ page }) => {
    await page.goto('/app/x');
    await page.getByRole('button', { name: /create x/i }).click();
    await page.getByLabel(/name/i).fill('My Test X');
    await page.getByRole('button', { name: /^create$/i }).click();
    await expect(page).toHaveURL(/\/app\/x\/[a-z0-9-]+$/);
    await expect(page.getByText('My Test X')).toBeVisible();
  });

  test('shows validation errors when name is empty', async ({ page }) => {
    await page.goto('/app/x/new');
    await page.getByRole('button', { name: /^create$/i }).click();
    await expect(page.getByText(/name is required/i)).toBeVisible();
  });
});
```

Use `getByRole` and `getByLabel` — these match how users (and screen readers) navigate.

---

## Coverage Targets

| Layer | Target |
|---|---|
| Unit (utils, hooks, services) | ≥80% line coverage |
| Component | All states (loading/empty/error/data) per component |
| Integration | Every endpoint, both happy and primary error paths |
| E2E | One per critical flow (5-10 total for MVP) |

Coverage % is a smoke alarm, not a goal. 100% coverage with bad tests is worse than 60% with good tests.

---

## What NOT to Test

- Implementation details (CSS class names, internal state)
- Snapshot tests of large components (brittle, no diagnostic value)
- 3rd-party libraries
- Generated code (Prisma client, etc.)

Test **behavior** the user (or API consumer) can observe.

---

## Test Speed

Targets:
- Unit + component suite: <30s
- Integration suite: <2 min
- E2E suite: <5 min
- Pre-push hook: unit + component (fast)
- CI on PR: all of the above

If suites get slower, parallelize before optimizing. Vitest, Jest, and Playwright all parallelize natively.

---

## Checklist

- [ ] Vitest configured for unit + component
- [ ] Vitest configured for integration with real DB
- [ ] Playwright configured for e2e
- [ ] MSW set up for HTTP mocking
- [ ] Factory functions for every test entity
- [ ] DB truncate + seed in `beforeEach` for integration
- [ ] Component test helper (`renderWithProviders`)
- [ ] Auth helper for e2e (`loginAs`)
- [ ] Tests live next to source (component-level)
- [ ] Tests use `getByRole` / `getByLabel`, not CSS selectors
- [ ] No `data-testid` unless absolutely necessary
- [ ] Coverage threshold enforced in CI
- [ ] CI runs full suite on every PR
- [ ] Pre-commit / pre-push runs fast tests

---

## Pitfalls

- **Mocking your own code** → testing the mock, not the code. Mock at boundaries (HTTP, DB external), not internally.
- **Testing implementation** → tests break on harmless refactors. Test behavior.
- **Snapshot every component** → 1000-line snapshot diffs, nothing learned. Use rarely, only for stable output.
- **No integration tests** → unit tests pass, prod breaks. Integration catches contract drift.
- **E2E for everything** → slow, flaky CI. Use e2e for critical flows only.
- **Shared test DB state across tests** → flaky, order-dependent. Truncate per test.
- **Real APIs in tests** → flaky, rate-limited. Mock with MSW.
- **`data-testid` everywhere** → tests don't match how users navigate. Use accessible queries.

---

## Related Patterns

- `06-states.md` — components have 4 states to test
- `07-rbac.md` — permission tests are integration tests

---

## Last Updated

YYYY-MM-DD — by `<project>`
