# 05 — Error Handling

> Errors at every layer: API, validation, network, unexpected, render. Each gets the right UX.

**Pattern family:** Error handling

---

## Purpose

A coherent error story end-to-end. Users always know what went wrong AND what to do. Developers always have enough context to debug.

---

## The Error Taxonomy

Six categories, each with a distinct handling pattern:

| Category | Examples | UX | Where handled |
|---|---|---|---|
| **Validation (client)** | Required field empty | Inline under field | Form (RHF + Zod) |
| **Validation (server, 422)** | Email already taken | Inline under field | Mutation hook → `setError` |
| **Authorization (401/403)** | Session expired, no permission | Redirect to login OR fallback UI | API client interceptor + boundary |
| **Not found (404)** | Resource missing/deleted | Friendly "not found" page | Query hook + route |
| **Server error (5xx)** | Backend down, DB error | Toast OR error card with retry | Mutation/query hooks |
| **Network / offline** | No internet, timeout | Banner + offline mode | API client + global handler |
| **Unexpected (render)** | Component threw | Error boundary fallback | React `<ErrorBoundary>` |

---

## The Canonical API Error Shape

ALL backend errors return this exact shape. Standardize early.

```json
{
  "error": {
    "code": "VALIDATION_FAILED",
    "message": "One or more fields are invalid",
    "details": [
      { "field": "email", "code": "EMAIL_TAKEN", "message": "Email already in use" }
    ],
    "requestId": "req_abc123"
  }
}
```

Backend: every error path wraps in this shape. Even unexpected errors.
Frontend: a typed `ApiError` class parses this shape; everything else is "unknown".

```typescript
// lib/api-error.ts
export class ApiError extends Error {
  constructor(
    public status: number,
    public code: string,
    message: string,
    public details: Array<{ field: string; code: string; message: string }> = [],
    public requestId?: string
  ) { super(message); }
}

export class ApiValidationError extends ApiError {
  get fields() { return this.details; }
}
```

---

## The `humanizeError` Function

ONE function that converts any error to a user-facing string.

```typescript
// lib/humanize-error.ts
export function humanizeError(err: unknown, t = defaultT): string {
  if (err instanceof ApiValidationError) {
    return t('errors.validation', 'Please fix the highlighted errors');
  }
  if (err instanceof ApiError) {
    switch (err.code) {
      case 'UNAUTHORIZED': return t('errors.unauthorized', 'Please sign in again');
      case 'FORBIDDEN': return t('errors.forbidden', "You don't have permission for that");
      case 'NOT_FOUND': return t('errors.notFound', "That doesn't exist anymore");
      case 'RATE_LIMITED': return t('errors.rateLimit', 'Too many requests. Try again shortly.');
      case 'CONFLICT': return t('errors.conflict', err.message);
      default: return err.message || t('errors.unknown', 'Something went wrong');
    }
  }
  if (err instanceof Error && err.message === 'Network Error') {
    return t('errors.network', "Can't reach the server. Check your connection.");
  }
  return t('errors.unknown', 'Something went wrong');
}
```

**Never** show raw stack traces, raw error objects, or "Error: ECONNREFUSED" to users. Always humanize.

---

## The API Client Interceptor

The API client centralizes:
- Adding auth tokens
- Parsing errors into `ApiError` instances
- Global handling of 401 (redirect to login)
- Request ID propagation
- Retry on idempotent + transient errors

```typescript
// services/apiClient.ts
import axios from 'axios';

export const apiClient = axios.create({ baseURL: import.meta.env.VITE_API_URL });

apiClient.interceptors.request.use((config) => {
  const token = authStore.getState().token;
  if (token) config.headers.Authorization = `Bearer ${token}`;
  config.headers['X-Request-Id'] = crypto.randomUUID();
  return config;
});

apiClient.interceptors.response.use(
  (res) => res,
  (err) => {
    const status = err.response?.status;
    const body = err.response?.data?.error;

    if (status === 401 && !err.config.url.includes('/auth/')) {
      authStore.getState().logout();
      window.location.href = '/login';
      return Promise.reject(err);
    }

    if (body) {
      const ApiErr = status === 422 ? ApiValidationError : ApiError;
      return Promise.reject(new ApiErr(status, body.code, body.message, body.details, body.requestId));
    }
    return Promise.reject(err);
  }
);
```

---

## React Error Boundaries

Two boundaries per app, minimum:

### Root boundary (catches everything)

```typescript
// app/RootErrorBoundary.tsx
<ErrorBoundary
  fallback={({ error, reset }) => (
    <ErrorPage
      title="Something went wrong"
      description="We've been notified."
      onRetry={reset}
      onHome={() => navigate('/')}
    />
  )}
  onError={(error, info) => Sentry.captureException(error, { extra: info })}
>
  <RouterProvider />
</ErrorBoundary>
```

### Per-feature boundary (catches feature crashes)

Each major page wraps in a boundary so one broken page doesn't kill the app shell.

```typescript
<ErrorBoundary fallback={<FeatureErrorCard />}>
  <XListPage />
</ErrorBoundary>
```

---

## Per-State UX Recipes

### Query error
```typescript
{isError && (
  <ErrorCard
    title={t('common.couldntLoad', "Couldn't load")}
    message={humanizeError(error)}
    requestId={error instanceof ApiError ? error.requestId : undefined}
    onRetry={refetch}
  />
)}
```

### Mutation error
- Validation (422) → map to fields via `form.setError`
- Else → toast with humanized message

### Network offline
```typescript
useEffect(() => {
  const onOffline = () => toast.warning('Offline. Changes will sync when reconnected.', { duration: Infinity });
  const onOnline = () => toast.success('Back online');
  window.addEventListener('offline', onOffline);
  window.addEventListener('online', onOnline);
  return () => { window.removeEventListener('offline', onOffline); window.removeEventListener('online', onOnline); };
}, []);
```

### 404 from query
```typescript
const { data, isError, error } = useQuery({...});
if (error instanceof ApiError && error.status === 404) return <NotFoundPage />;
```

---

## Logging & Observability

- Frontend: Sentry captures unhandled errors AND mutation/query errors
- Backend: every error logged with `requestId`, `userId` (if known), input (sanitized), stack
- `requestId` echoed back to user in error UI so support can correlate

```typescript
// User sees:
"Couldn't load. Reference: req_abc123"
```

Support pastes `req_abc123` into log search → instant context.

---

## Checklist

- [ ] All API errors return canonical shape
- [ ] `ApiError` + `ApiValidationError` classes exist
- [ ] API client interceptor parses + handles 401 globally
- [ ] `humanizeError()` covers every known error code
- [ ] Root `<ErrorBoundary>` wraps router
- [ ] Per-feature boundaries on major pages
- [ ] Query errors show retry-able error card
- [ ] Mutation errors toast (or map to fields if 422)
- [ ] Network offline shown via banner/toast
- [ ] 404s from queries → friendly NotFound page
- [ ] `requestId` shown to user in error UI
- [ ] Sentry captures unhandled + handled errors
- [ ] Backend logs every error with full context
- [ ] No raw error messages shown to users
- [ ] No `console.log` in production code (use logger)
- [ ] Sensitive fields (passwords, tokens) NEVER logged

---

## Pitfalls

- **Showing raw error.message to users** → "Error: ECONNREFUSED tcp://..." — humanize.
- **Swallowing errors silently** → catch + ignore is worse than no catch. Always handle or rethrow.
- **No requestId** → support can't correlate user reports with logs. Add it from day one.
- **Validation handled twice (client AND in mutation)** → confusing duplicates. Schema + server is enough.
- **401 not handled globally** → every component handles it manually. Interceptor is the right place.
- **Error boundary too granular** → loses error context. Two levels: root + per-feature is right.

---

## Related Patterns

- `03-forms.md` — validation error mapping
- `04-mutations.md` — mutation error UX
- `06-states.md` — error component design

---

## Last Updated

YYYY-MM-DD — by `<project>`
