# Phase 02 — Tech Stack & Architecture

**Owner:** Human + agents
**Time:** 1 day
**Inputs:** `docs/prd.md`, `docs/data-model.md`, `docs/risks.md`
**Outputs:** `docs/tech-stack.md`, `docs/architecture.md`, `docs/nfr.md`

---

## Goal

Make foundational tech decisions deliberately. These constrain everything downstream — bad choices here mean pain forever.

---

## Step 2.1: Tech Stack Decision

### Default to a Shipkit stack preset

Open `docs/stacks/` and pick the preset that matches your project type:
- `web-saas.md` — web SaaS apps (most common)
- `mobile.md` — React Native + Expo apps
- `internal-tool.md` — internal/admin tools
- `api-only.md` — backend-only or API-first projects

**Strong default: use the preset as-is.** Deviations cost time, increase risk, and break Shipkit's compounding wisdom.

### When to deviate

Valid reasons:
- Client mandates a specific stack (use what they pay for)
- Project has a hard requirement the preset can't satisfy (e.g., real-time at scale needs a different DB)
- You've used Shipkit enough to know the preset doesn't fit (rare)

NOT valid reasons:
- "It looks cool"
- "I want to learn X"
- "The hot new thing"

### Research before deciding (Pattern 1: Fan-out)

If you ARE deviating from preset, run research:

**Agent A:** "Compare [option 1] vs [option 2] for [my use case]. Decision criteria: dev velocity, prod reliability, ecosystem maturity, hosting cost. Return as decision matrix."

**Agent B:** "Identify the top 3 risks of choosing [proposed alternative]. For each: probability, impact, mitigation."

**Agent C:** "What does the path-to-production look like with [proposed alternative]? Hosting, CI/CD, monitoring. Cost estimate."

Use `ask_user` to make the final call if it's genuinely ambiguous.

### Document in `docs/tech-stack.md`

Required sections:
- Frontend (framework, build tool, styling, UI library, state management)
- Backend (framework, runtime, ORM)
- Database (primary, cache, queue if needed)
- Auth (provider/library, session strategy)
- Hosting (frontend, backend, DB, file storage)
- Monitoring (errors, analytics, uptime)
- Email (if applicable)
- Background jobs (if applicable)
- AI/LLM (if applicable)

For each: the choice, 1-2 sentence rationale, alternatives considered, when we'd reconsider.

---

## Step 2.2: Architecture Design

### Run parallel research (Pattern 1: Fan-out)

**Agent A — High-level architecture:**
> "Design the high-level architecture for a [project type] using [stack]. Cover: layers, module boundaries, data flow request → response, auth flow. Return as text diagrams + 2-3 paragraph explanation."

**Agent B — Folder structure:**
> "Recommend a folder structure for [stack] suitable for a [project type]. Cover frontend and backend. Include rationale. Show 2-3 levels deep with example files."

**Agent C — Auth & authz patterns:**
> "Design the auth/authz patterns for [stack] with [auth choice]. Cover: signup, login, session lifetime, refresh, protected routes, RBAC if needed, password reset. Return as flow diagrams."

**Agent D — Real-time strategy (if needed):**
> "Should this project use WebSockets, polling, or SSE for [real-time use cases]? Recommend with rationale. Show implementation pattern in [stack]."

### Synthesize into `docs/architecture.md`

Required sections:
- **High-level diagram** (text-based: ASCII boxes/arrows)
- **Folder structure** (decided once, followed forever)
- **Module boundaries** (what's a "module," how do they relate)
- **Data flow** (request → middleware → handler → service → DB → response)
- **Auth flow** (signup, login, session, refresh, logout)
- **Authorization model** (roles, permissions, where checks live)
- **Real-time strategy** (or "N/A" with rationale)
- **Error handling philosophy** (where errors are caught, how they surface)
- **Logging philosophy** (what's logged, what's not, structured?)
- **Database conventions** (migrations workflow, naming, indexing strategy)
- **File storage** (where, how, signed URLs?)
- **Background jobs** (queue, retries, idempotency)
- **i18n** (if applicable — pipeline, defaults, namespace strategy)
- **Testing strategy** (unit / integration / e2e — what for each)

---

## Step 2.3: Non-Functional Requirements

Often skipped, always regretted. Write `docs/nfr.md`:

### Performance
- Page load target (e.g., LCP <2.5s, TTI <3s)
- API response target (e.g., p95 <300ms)
- Acceptable list sizes (e.g., 1000+ items must paginate)
- Asset budget (e.g., initial JS bundle <200kb gzipped)

### Accessibility
- Target: WCAG 2.1 AA minimum (raise to AAA for client/enterprise if requested)
- Keyboard navigation: every interactive element
- Screen reader: every interactive element labeled
- Color contrast: ≥4.5:1 for text, ≥3:1 for UI elements
- Focus management: visible, predictable

### Browser support
- Modern evergreen browsers (last 2 versions of Chrome, Firefox, Safari, Edge)
- Mobile Safari + Chrome Android (last 2 versions)
- No IE support unless client mandates

### Mobile responsiveness
- Breakpoints: 640 / 768 / 1024 / 1280 / 1536 (Tailwind default) or as defined
- Touch targets: ≥44x44px
- Test devices/widths: list them

### Internationalization
- Languages: [list] or "English only for v1, i18n-ready"
- Locale: date/number/currency formats per locale
- RTL support: yes / no
- Translation pipeline: defined or "manual until needed"

### Security
- Rate limiting strategy
- CSRF protection (if applicable to stack)
- Input validation (where, library)
- XSS protection
- SQL injection (ORM handles, manual queries audited)
- Secrets management (where stored, rotation)
- Auth token storage (httpOnly cookie vs localStorage decision)
- Password requirements
- Account lockout / brute-force protection

### Observability
- Error tracking (Sentry, etc.)
- Analytics (privacy-friendly preferred)
- Uptime monitoring
- Structured logging (yes/no, format)
- Request tracing (yes/no)

### Reliability
- Backup strategy (DB, files)
- RPO / RTO targets
- Rollback strategy
- Feature flag strategy (if applicable)

---

## The Discipline

- **One decision at a time.** Don't let agents propose 10 architectural choices in one response. Each decision deserves explicit consideration.
- **Lock the stack at end of phase.** No mid-build stack changes. If you discover a problem, work around it; don't rewrite.
- **Default to boring.** Familiar tech ships faster and fails less. Don't innovate on stack; innovate on product.
- **Document the why, not just the what.** Future-you (and any future engineer) needs the rationale.

---

## Ready for Phase 03 when

- [ ] `docs/tech-stack.md` complete with rationale per choice
- [ ] `docs/architecture.md` covers all 14 required sections
- [ ] `docs/nfr.md` has explicit targets, not vague intentions
- [ ] Risks from `docs/risks.md` are addressed by the architecture
- [ ] You could explain every choice in a 60-second pitch
- [ ] No mid-build pivots are tempting

---

## Common Failures

| Failure | Symptom | Fix |
|---|---|---|
| Agent chose the stack | You can't defend the choices | Re-do with explicit rationale |
| Vague NFRs | "Performance: good" | Numeric targets |
| Skipped auth design | Auth bugs in Phase 06 | Design completely now |
| No error handling philosophy | Inconsistent error UX later | Define now |
| No folder structure | Each module placed differently | Decide once, follow forever |
| Over-architected | Microservices for a v1 | Monolith first; split later if needed |

---

## Update `docs/STATE.md`

```markdown
Current phase: 03 — Scaffold & Conventions
Phase 02 completed: <date>
Stack locked: <list key choices>
Next steps: see docs/phases/03-scaffold.md
```
