# Stack Preset: API-Only / Backend-Only

**For:** APIs without a CJ-built frontend. Public APIs, internal services, webhooks, agent backends.

---

## Stack

### Backend
- **Framework:** Hono (default, lean and fast) OR NestJS (if complex domain)
- **Runtime:** Bun (with Hono) or Node 20+ (with NestJS)
- **Language:** TypeScript strict
- **ORM:** Prisma
- **Validation:** Zod (also for request/response schemas)
- **API docs:** OpenAPI via `hono/zod-openapi` or `@nestjs/swagger`

### DB & Infra
- **Primary DB:** PostgreSQL 16
- **Cache:** Redis 7 (if needed for rate limiting, sessions, queues)
- **Queue:** BullMQ (NestJS) or own queue impl (Hono)

### Auth (depends on API audience)
- **Public API:** API keys + (optional) OAuth client credentials
- **Internal services:** mTLS or shared secrets (HMAC-signed requests)
- **Webhooks (incoming):** signature verification per provider
- **User-facing API:** JWT or session cookies (depends on consumer)

### Hosting
- **Default:** Railway or Fly.io
- **Edge-friendly Hono:** Cloudflare Workers
- **High-throughput:** Fly.io with multiple regions

### Monitoring
- **Errors:** Sentry
- **APM (if needed):** Sentry tracing or OpenTelemetry
- **Logs:** Structured JSON, aggregated to BetterStack / Datadog / Axiom
- **Uptime:** Better Stack or equivalent

### Dev tooling
- **Package manager:** pnpm or bun
- **Tests:** Vitest for unit; supertest/HTTP-level for integration
- **Load testing:** k6
- **CI:** GitHub Actions

---

## When to Pick This Preset

- Public API as the product
- Microservice in a larger system
- Webhook receiver
- Agent backend (tools for LLM agents)
- BFF (backend for frontend) for someone else's frontend

## When NOT to Pick This Preset

- Need a frontend → use web-saas / mobile / internal-tool
- Need real-time UI → use web-saas
- Marketing surface needed → use web-saas

---

## NFR Defaults (stricter than UI presets)

- API p95 latency: <200ms
- API p99: <500ms
- Throughput: define explicit target (RPS)
- Uptime: 99.9% target minimum
- Idempotency on all writes
- Versioning strategy defined upfront (URL versioning preferred: `/v1/`)
- Backward compatibility commitments documented
- Rate limiting: ALWAYS

---

## Folder Structure Default

```
<project>/
├── src/
│   ├── routes/              # Hono routes / NestJS modules
│   ├── services/            # business logic
│   ├── lib/                 # utilities, helpers
│   ├── middleware/          # auth, rate limit, logging
│   ├── schemas/             # Zod schemas (input/output)
│   ├── types/
│   ├── config/              # env, secrets
│   └── main.ts
├── prisma/
│   ├── schema.prisma
│   └── migrations/
├── tests/
│   ├── unit/
│   ├── integration/
│   └── load/                # k6 scripts
├── docs/                    # Shipkit docs + API docs
│   └── api/                 # OpenAPI spec, examples
├── memory/
├── prompts/
├── checklists/
├── CLAUDE.md
└── README.md
```

---

## API-Specific DoD Additions

Beyond standard module DoD:

- [ ] OpenAPI spec updated (auto-generated from Zod schemas where possible)
- [ ] Request/response examples in docs
- [ ] Error codes documented (canonical list)
- [ ] Idempotency key supported on writes
- [ ] Rate limit headers in responses
- [ ] Versioning honored (no breaking changes to existing version)
- [ ] Deprecation path defined for any retired endpoint
- [ ] Load test passing at target RPS

---

## Versioning Discipline

- All endpoints under `/v1/...` from day one
- Breaking changes require `/v2/...` AND deprecation period for v1
- Deprecation: 90 days minimum public, 30 days internal
- Sunset header on deprecated endpoints

## Idempotency

For every write endpoint:
- Accept `Idempotency-Key` header
- Cache response keyed by `(key, user/api-key)` for 24h
- Return cached response on duplicate

## Rate Limiting

Tiers:
- Auth endpoints: aggressive (10/min/IP)
- Read endpoints: generous (100/min/user)
- Write endpoints: moderate (30/min/user)
- Webhook endpoints: based on provider expectations

Headers on every response:
- `X-RateLimit-Limit`
- `X-RateLimit-Remaining`
- `X-RateLimit-Reset`

---

## Hidden Cost Sanity Check

| Item | Cost (1k users, 10 RPS) |
|---|---|
| Railway/Fly backend | $5-30/mo |
| Postgres | $5-25/mo |
| Redis (if used) | $0-15/mo |
| Sentry | $0-26/mo |
| Logs aggregator | $0-30/mo |

**Realistic monthly:** $20-100/mo at small scale.

---

## API-Specific Patterns

- **Error response shape:**
  ```json
  {
    "error": {
      "code": "VALIDATION_FAILED",
      "message": "Human-readable summary",
      "details": [{"field": "email", "issue": "invalid"}],
      "requestId": "req_abc123"
    }
  }
  ```
- **Pagination:** cursor-based for large datasets; offset for small/static
- **Filtering:** `?filter[field]=value` (consistent shape)
- **Sorting:** `?sort=field&order=asc|desc`
- **Sparse fields:** `?fields=id,name,email` to reduce payload
