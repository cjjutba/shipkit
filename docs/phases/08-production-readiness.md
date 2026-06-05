# Phase 08 — Production Readiness

**Owner:** Agents (CJ verifies)
**Time:** 1-2 days
**Inputs:** All Phase 07 audits actioned
**Outputs:** Production-Readiness checklist (`checklists/production-readiness.md`) green

---

## Goal

Make sure the app can actually run reliably in production over time, not just on launch day.

---

## The 5 Categories

### 8.1 Observability

Spawn one execute agent per integration. Don't try to do all at once.

**Error tracking:**
- Sentry (or equivalent) on frontend AND backend
- Source maps uploaded in prod build
- Release tracking (errors tagged with deploy SHA)
- User context captured (without PII overreach)
- Verified by triggering a test error post-deploy

**Logging:**
- Structured logs (JSON) in production
- Request ID propagation
- Sensitive fields redacted (passwords, tokens, PII)
- Log level configurable via env

**Analytics:**
- Privacy-friendly analytics (Plausible, Umami) — minimum
- Core events tracked (signup, key actions, errors)
- Cookie banner if EU traffic + analytics requires it

**Uptime monitoring:**
- External pinging (Better Stack, UptimeRobot, etc.)
- Status page (optional, but nice for client work)
- Alerts to email/Slack/Discord on downtime

### 8.2 Data Safety

**Backups:**
- Automated DB backups (verify the provider has them — most managed Postgres do)
- Verify backup restore procedure works (do this once — actually restore to a test DB)
- File storage backups (if applicable)

**Migration safety:**
- All migrations idempotent (audited)
- Migration rollback strategy documented
- Failed-migration recovery documented

**Data integrity:**
- Foreign key constraints in place
- Critical fields have NOT NULL
- Cascading deletes where appropriate, restricted where not

### 8.3 Environment Hygiene

- `.env.example` complete and accurate (re-verify)
- Production env vars stored in hosting secret manager (NEVER in code)
- Staging env mirrors production config
- Local dev works from a fresh clone (`git clone && install && copy env && run` — verify)
- Secret rotation procedure documented (even if simple)

### 8.4 Performance Under Load

For a portfolio/MVP, you don't need true load testing, but at minimum:

- Test with throttled network (Chrome DevTools Slow 3G) — does it still feel okay?
- Seed a list with 1000+ items — does pagination work, is it fast?
- Test with a slow backend (artificial 2s delay) — does the UI handle it?
- Test concurrent edits (two browser tabs) — what happens?
- DB connection pooling configured for production traffic

For client/enterprise work, add:
- Real load test (k6, Artillery) on critical endpoints
- Sustained-load test (30+ min) to catch memory leaks
- Capacity planning (when do we need to scale up?)

### 8.5 Documentation

**README.md:**
- What the app is (1 paragraph)
- Live demo link
- Screenshots (3-5)
- Tech stack
- How to run locally (step-by-step)
- How to deploy (or link to deploy docs)
- Contributing (if open source)

**ARCHITECTURE.md** (high-level, public-friendly):
- System overview diagram
- Key technical decisions
- Where to find things

**Operational docs (private, for future you / team):**
- How to deploy
- How to rollback
- How to restore from backup
- How to access logs
- How to handle the most common production issues
- Who has access to what

---

## The Discipline

- **Test, don't hope.** Triggered test error in Sentry, restored a backup, verified env vars in prod — actually do these, don't assume.
- **Document operational stuff.** Future you in 6 months won't remember how to rollback. Write it down.
- **Don't over-engineer.** A portfolio app doesn't need load tests. A client app might. Match rigor to context.
- **`.env.example` is a public contract.** It tells the next engineer exactly what's needed. Keep it tidy and complete.

---

## Ready for Phase 09 when

- [ ] `checklists/production-readiness.md` is green
- [ ] You've triggered a test error and seen it in Sentry
- [ ] You've restored a backup to a test environment (at least once, ever)
- [ ] You've run the app on Slow 3G and it's acceptable
- [ ] README has screenshots and run instructions
- [ ] Operational docs exist for deploy/rollback/access

---

## Common Failures

| Failure | Symptom | Fix |
|---|---|---|
| Sentry "set up" but never tested | First real error is invisible | Trigger a test error |
| Backups assumed, never tested | Catastrophic data loss when needed | Run a restore drill once |
| `.env.example` drifted | Future engineer can't run it | Re-verify before phase complete |
| No operational docs | Can't rollback when you need to | Write the runbooks |
| Skipped this phase | Production fires in Phase 09 | Do not skip |

---

## Update `docs/STATE.md`

```markdown
Current phase: 09 — Deployment & Observability
Phase 08 completed: <date>
Production-Readiness checklist: green
Observability: Sentry, <analytics>, <uptime>
Next steps: see docs/phases/09-deploy-and-iterate.md
```
