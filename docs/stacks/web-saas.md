# Stack Preset: Web SaaS

**For:** B2B/B2C web SaaS apps. The default for most CJ projects.

---

## Stack

### Frontend
- **Framework:** React 19 + Vite + TypeScript
- **Styling:** Tailwind CSS
- **UI library:** shadcn/ui (copy-paste components)
- **State (server):** TanStack Query (React Query)
- **State (client):** Zustand
- **Forms:** React Hook Form + Zod
- **Routing:** React Router v6+ (or TanStack Router for type-safety)
- **Icons:** Lucide React

### Backend
- **Framework:** NestJS (opinionated, batteries included) OR Hono (lean, modern)
  - Use NestJS when: complex domain, RBAC, BullMQ jobs, lots of modules
  - Use Hono when: simple API, edge deployment, minimal boilerplate
- **Runtime:** Node 20+ (use Bun if Hono)
- **ORM:** Prisma
- **Validation:** Zod (shared with frontend)

### Database & Infra
- **DB:** PostgreSQL 16
- **Cache / queue (if needed):** Redis 7 + BullMQ
- **File storage:** S3-compatible (R2, B2, or AWS S3)
- **Search (if needed):** Postgres full-text first; Meilisearch/Typesense if scaling

### Auth
- **Default:** Better-Auth (modern, flexible, self-hosted)
- **Alternative:** Clerk (fastest setup, paid at scale)
- **Strategies:** Email/password + magic link; OAuth (Google/GitHub) optional

### Real-time (if needed)
- **WebSockets:** Socket.io (NestJS) or native ws (Hono)
- **Alternative:** Polling with TanStack Query refetch intervals

### Hosting
- **Frontend:** Vercel (default) or Cloudflare Pages
- **Backend:** Railway (default) or Fly.io or Render
- **DB:** Railway Postgres / Neon / Supabase
- **Files:** Cloudflare R2 (cheapest egress)

### Monitoring
- **Errors:** Sentry
- **Analytics:** Plausible or Umami (privacy-friendly, EU-safe)
- **Uptime:** Better Stack or UptimeRobot

### Email
- **Transactional:** Resend (default) or Postmark
- **Templates:** React Email

### Dev tooling
- **Package manager:** pnpm
- **Repo style:** Monorepo (pnpm workspaces) when backend+frontend separate; single repo otherwise
- **Linting:** ESLint + Prettier
- **Type-checking:** strict tsconfig
- **Tests:** Vitest (unit/integration), Playwright (e2e)
- **CI/CD:** GitHub Actions

---

## When to Pick This Preset

- Web app with user accounts
- B2B SaaS
- B2C SaaS
- Marketplace
- Admin portal that needs to grow into a SaaS

## When NOT to Pick This Preset

- Mobile-first product → use `mobile.md`
- Pure marketing site → use a simpler static-site setup (not in Shipkit yet)
- Internal tool with no public surface → use `internal-tool.md`
- API-only product → use `api-only.md`

---

## Hidden Cost Sanity Check

| Item | Free tier | At 1k users/mo |
|---|---|---|
| Vercel (frontend) | Yes | ~$0-20 |
| Railway (backend) | Trial | ~$5-20 |
| Railway/Neon DB | Free tier | ~$5-20 |
| Cloudflare R2 | 10GB free | ~$0-5 |
| Resend | 3k emails/mo free | ~$0-20 |
| Sentry | 5k events free | ~$0-26 |
| Plausible | $0 self-host / $9 hosted | $9 |
| Domain | $10/yr | $10/yr |

**Realistic monthly cost at 1k users:** $30-100/mo. Portfolio MVP: $10-30/mo with free tiers.

---

## NFR Defaults

- Lighthouse: ≥90 on every main route
- LCP: <2.5s
- INP: <200ms
- API p95: <300ms
- WCAG 2.1 AA minimum
- Browsers: last 2 evergreen + mobile Safari/Chrome

---

## Folder Structure Default

```
<project>/
├── apps/
│   ├── web/                 # React frontend
│   │   ├── src/
│   │   │   ├── app/         # router, providers
│   │   │   ├── pages/       # route components
│   │   │   ├── components/  # UI primitives (shadcn here)
│   │   │   ├── features/    # feature modules
│   │   │   ├── lib/         # utilities
│   │   │   ├── hooks/       # shared hooks
│   │   │   ├── services/    # API clients
│   │   │   ├── store/       # zustand
│   │   │   ├── types/       # global types
│   │   │   └── styles/      # global CSS
│   │   └── public/
│   └── api/                 # NestJS backend
│       ├── src/
│       │   ├── common/      # decorators, guards, filters
│       │   ├── config/      # env config modules
│       │   ├── infrastructure/  # db, cache, storage, queue
│       │   ├── modules/     # feature modules (per domain)
│       │   └── main.ts
│       └── prisma/
│           ├── schema.prisma
│           └── migrations/
├── packages/                # shared code (if monorepo)
│   ├── types/               # shared types between web/api
│   └── config/              # shared lint/ts configs
├── docs/                    # Shipkit docs go here
├── memory/
├── prompts/
├── checklists/
├── CLAUDE.md
└── README.md
```

If using Hono instead of NestJS, the `apps/api` becomes leaner (routes + handlers, no module decorators).

---

## CI/CD Default

GitHub Actions workflow on every PR:
1. Install dependencies (cached)
2. Lint (frontend + backend)
3. Typecheck (frontend + backend)
4. Test (Vitest)
5. Build (frontend + backend)
6. Format check

Branch protection on `main`:
- Require PR review (or self for solo)
- Require status checks to pass
- No force-push

Auto-deploy:
- Preview environment on every PR (Vercel does this automatically; Railway with `railway-action` or manual)
- Production deploy on merge to main

---

## Quick-Start Dependency List

Use these as the minimum for `docs/tech-stack.md` Phase 02 fill-in:

```
React ^19
Vite ^5
TypeScript ^5
Tailwind ^3
@tanstack/react-query ^5
zustand ^4
react-hook-form ^7
zod ^3
react-router-dom ^6
lucide-react ^0.x
clsx ^2 + tailwind-merge ^2  (or cva)

NestJS ^11 (or Hono ^4)
Prisma ^7
@nestjs/swagger ^11 (if NestJS, for API docs)
bullmq ^5 (if jobs)
socket.io ^4 (if real-time)

Sentry SDK for both frontend and backend
@better-auth/* (or @clerk/clerk-react + @clerk/backend)

Vitest ^2
Playwright ^1
```
