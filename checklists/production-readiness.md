# Production Readiness Checklist

Run before declaring Phase 08 complete. Every box checked, every claim verified.

---

## Observability

### Error tracking
- [ ] Sentry (or equivalent) configured on frontend
- [ ] Sentry configured on backend
- [ ] Source maps uploaded with each prod build
- [ ] Release tag = deploy SHA (so errors are correlated)
- [ ] User context attached to errors (without PII overreach)
- [ ] **Verified by triggering a test error** — saw it in dashboard
- [ ] Alerts configured (email / Slack / Discord) for new error spikes

### Logging
- [ ] Structured logs (JSON) in production
- [ ] Each request has a request ID propagated through logs
- [ ] Sensitive fields redacted (passwords, tokens, full PII)
- [ ] Log level configurable via env var
- [ ] Logs accessible (hosting provider dashboard or aggregator)

### Analytics
- [ ] Privacy-friendly analytics installed (Plausible/Umami) OR Plausible-equivalent
- [ ] Core events tracked: signup, signin, key actions, errors
- [ ] Cookie banner present if EU traffic and analytics requires
- [ ] **Verified** — visited the app, saw events in dashboard

### Uptime
- [ ] External uptime monitor configured (Better Stack, UptimeRobot, etc.)
- [ ] Checks main public URL and one auth-required URL
- [ ] Alerts go to a channel you actually watch
- [ ] (Optional) Public status page

---

## Data Safety

### Backups
- [ ] Automated DB backups (provider feature or scheduled job)
- [ ] Backup frequency appropriate for the product (daily minimum for SaaS)
- [ ] Backup retention defined (7d / 30d / etc.)
- [ ] **Restore drill completed** — restored a backup to test environment, app worked

### File storage backups (if applicable)
- [ ] User-uploaded files backed up
- [ ] Restore tested

### Migration safety
- [ ] All migrations audited for idempotency on index/constraint ops
- [ ] Migration rollback strategy documented
- [ ] Recovery from failed migration documented

---

## Environment Hygiene

- [ ] `.env.example` complete and current (matches actual prod vars)
- [ ] Production env vars in hosting provider's secret manager
- [ ] No secrets in code (grep'd: keys, tokens, passwords)
- [ ] No secrets in git history (verified — and rotated if found)
- [ ] Staging env mirrors prod config
- [ ] Local dev works from fresh clone (verified end-to-end)
- [ ] Secret rotation procedure documented (even if simple)

---

## Performance Under Load

### Minimum (portfolio/MVP)
- [ ] Tested with throttled network (Slow 3G in Chrome DevTools) — feels acceptable
- [ ] Tested with 1000+ items in a list — pagination works, fast
- [ ] Tested with artificial slow backend (2s delay) — UI handles
- [ ] Tested 2 browser tabs editing same resource — concurrency handled
- [ ] DB connection pooling configured

### Additional for client/enterprise
- [ ] Load test run with k6/Artillery on critical endpoints
- [ ] Sustained-load test (30+ min) — no memory leaks observed
- [ ] Capacity plan documented (when to scale up)

---

## Security Confirmations

- [ ] Phase 07 security audit findings all addressed (Critical/High)
- [ ] No secrets in repo
- [ ] Auth tested with malformed tokens — fails safely
- [ ] CSRF protection where applicable
- [ ] Rate limiting on auth endpoints
- [ ] Dependency CVE scan clean (or accepted with notes)

---

## Documentation

### README.md
- [ ] What the app is (1 paragraph)
- [ ] Live demo link
- [ ] Screenshots (3-5)
- [ ] Tech stack
- [ ] How to run locally (step-by-step)
- [ ] How to deploy (or link)
- [ ] License

### ARCHITECTURE.md (public-friendly)
- [ ] System overview diagram
- [ ] Key technical decisions
- [ ] Where to find things

### Operational docs (private)
- [ ] How to deploy
- [ ] How to rollback
- [ ] How to restore from backup
- [ ] How to access logs in production
- [ ] How to handle top 3 common issues
- [ ] Access list (who has access to what)

---

## Verification Drill

End by simulating a real production incident:

- [ ] Triggered a test error → saw it in Sentry
- [ ] Restored a backup → app works on restored DB
- [ ] Performed a rollback drill → previous version live, then rolled forward
- [ ] Tested forgot-password flow end-to-end with real email
- [ ] Tested signup with a fresh email
- [ ] Tested signin
- [ ] Tested logout
- [ ] Verified Sentry shows YOUR test session

---

## Sign-off

- [ ] CJ has reviewed and signed off
- [ ] Date signed off: ____
- [ ] Production URL: ____

Once green, Phase 09 (Deploy + Iterate) begins.
