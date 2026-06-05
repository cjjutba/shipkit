# Stack Preset: Internal Tool

**For:** Admin panels, ops dashboards, internal tooling. Speed > polish. Private audience.

---

## Stack

### Frontend
- **Framework:** React 19 + Vite + TypeScript
- **Styling:** Tailwind CSS
- **UI library:** shadcn/ui (lots of admin patterns built-in: tables, command, sidebar)
- **State (server):** TanStack Query
- **State (client):** Zustand (minimal — most state is server state)
- **Forms:** React Hook Form + Zod
- **Tables:** TanStack Table
- **Routing:** React Router

### Backend
- **Framework:** Hono (lean) OR NestJS if domain complexity demands
- **ORM:** Prisma
- **Validation:** Zod (shared)

### DB
- **PostgreSQL 16** (managed)
- **No Redis** unless explicitly needed (most internal tools don't)

### Auth
- **SSO if company has it:** Auth.js with Google / Microsoft / Okta
- **Otherwise:** Better-Auth + email/password
- **NEVER:** rolling your own auth for internal tools (you'd be surprised)

### Hosting
- **Internal cloud:** Whatever the company uses
- **Cheap personal:** Coolify on Hetzner / Railway / Fly
- **Behind VPN** if truly internal-only

### Monitoring
- **Errors:** Sentry (free tier fine)
- **Analytics:** Minimal — internal tools usually don't need analytics
- **Uptime:** Optional for internal-only

### Dev tooling
- **Package manager:** pnpm
- **Tests:** Vitest minimum; e2e only for critical flows
- **CI:** Lighter — build + lint + typecheck; tests as added bonus

---

## When to Pick This Preset

- Admin panel for a SaaS product
- Internal ops tool (CSV import, bulk operations, reports)
- Customer support tool
- Data viewer / explorer
- Anything where the audience is the company

## When NOT to Pick This Preset

- Public-facing SaaS → use `web-saas.md`
- Needs polished marketing site → use `web-saas.md`
- Mobile workflows → use `mobile.md`

---

## What Internal Tools Can Skip (vs. SaaS preset)

- Marketing landing page
- Privacy-friendly analytics (use whatever; users are coworkers)
- Cookie banner
- A11y polish above WCAG 2.1 AA (still hit AA — internal users include disabled employees)
- Internationalization (usually one language internally)
- SEO concerns
- Advanced rate limiting (internal traffic)
- Soft launch / Product Hunt / case study (it's internal)

## What Internal Tools CANNOT Skip

- Auth + permissions (especially RBAC if multi-role)
- Audit logs (who did what — often a compliance requirement)
- Bulk operations done safely (confirmations, undo where possible)
- Export to CSV (someone will always need it)
- Error handling and clear error messages
- Real production deploy + rollback procedure
- Backups (data loss is data loss whether public or internal)

---

## NFR Defaults

- Performance: usable on a workstation; <2s for primary views
- A11y: WCAG AA (employees include disabled people)
- Browsers: whatever the company standardizes on (often Chrome only — confirm)
- Mobile: usually skip unless field workers use phones

---

## Folder Structure Default

Similar to web-saas but simpler — internal tools rarely need monorepo:

```
<project>/
├── src/
│   ├── pages/               # admin pages
│   ├── components/          # shadcn primitives
│   ├── features/            # feature modules
│   ├── hooks/
│   ├── services/
│   ├── lib/
│   ├── store/
│   └── types/
├── api/                     # backend
│   ├── routes/              # Hono routes
│   ├── services/
│   ├── lib/
│   └── prisma/
├── docs/                    # Shipkit docs
├── memory/
├── prompts/
├── checklists/
├── CLAUDE.md
└── README.md
```

---

## Common Internal-Tool Patterns

- **CSV import wizard:** preview → validate → confirm → background job → notify
- **Bulk actions:** select rows → action with confirmation → undo window
- **Audit log:** every mutation logged with user, timestamp, before/after
- **Impersonation:** support team can "view as user" (auditable)
- **Feature flags:** ship features behind flags, toggle per environment
- **Saved views/filters:** users save their common queries

---

## Hidden Cost Sanity Check

| Item | Cost |
|---|---|
| Hosting (Coolify on Hetzner) | ~$10/mo |
| Hosting (Railway) | ~$10-30/mo |
| Domain | $10/yr |
| Sentry free tier | $0 |
| Postgres on hosting provider | included |

**Realistic monthly cost:** $10-40/mo for personal/small-team internal tools.

---

## When to Promote to SaaS

If the internal tool starts being asked for by other companies — that's a signal. The migration path:
1. Add billing
2. Add multi-tenancy (already easy if you used user/workspace pattern)
3. Add public marketing landing
4. Promote to web-saas preset
5. Set NFRs higher (perf, a11y, SEO)
