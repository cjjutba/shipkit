# Module Definition of Done

Every module must pass this checklist before merging to main. No exceptions, no "I'll fix it later."

---

## Scope & Pattern

- [ ] Code in the correct layer/folder per `docs/architecture.md`
- [ ] Mirrors gold-standard module patterns (diff'd against reference)
- [ ] Only files in the approved plan were created/modified
- [ ] No features added beyond the module spec
- [ ] No unrelated refactors
- [ ] No shared configs modified (or explicitly approved)
- [ ] No new dependencies (or explicitly approved)

## Type & Code Quality

- [ ] TypeScript strict mode, no `any`, no `@ts-ignore` (or commented justification)
- [ ] No `console.log` left behind
- [ ] No commented-out code
- [ ] No `TODO` without a tracked issue link
- [ ] No magic numbers — extracted to constants/config
- [ ] Naming follows project conventions (per CLAUDE.md)

## UI Behavior (if frontend)

- [ ] Loading state present on every data fetch
- [ ] Error state present on every data fetch
- [ ] Empty state present on every list/collection
- [ ] Success feedback present on every mutation (toast or equivalent)
- [ ] Error feedback present on every mutation
- [ ] Forms have validation per `docs/reference/03-forms.md`
- [ ] Mutations have optimistic updates + rollback per `docs/reference/04-mutations.md`
- [ ] Button spinner / disabled state during async actions
- [ ] No "flash of unstyled content" / layout shift on load

## Accessibility

- [ ] Keyboard-navigable end-to-end
- [ ] Focus visible on every interactive element
- [ ] Focus trapped + restored in modals
- [ ] Every form field labeled (visible or aria-labelled)
- [ ] Form errors announced (aria-live or aria-describedby)
- [ ] Heading hierarchy correct (no h2 before h1, etc.)
- [ ] Color contrast meets AA (4.5:1 text, 3:1 UI)
- [ ] Touch targets ≥44px on mobile

## i18n (if applicable)

- [ ] Every user-facing string wrapped per project convention
- [ ] English defaults provided
- [ ] Interpolation uses project convention (e.g., `{{var}}`)
- [ ] Pluralization handled per project convention
- [ ] No template literals in translation calls
- [ ] No translation JSON files manually edited

## Backend / API (if applicable)

- [ ] Auth check on every protected endpoint
- [ ] RBAC check per `docs/reference/07-rbac.md`
- [ ] Input validation on every write endpoint (lengths, types, enums)
- [ ] DTOs defined per project convention
- [ ] Error responses use project's standard shape
- [ ] No raw SQL injection surfaces (or parameterized)
- [ ] No sensitive data in logs (passwords, tokens, PII)
- [ ] Rate limiting where required

## Database (if schema changed)

- [ ] Migration file created with proper timestamp + name
- [ ] Migration is idempotent for any index/constraint ops
- [ ] No `db push` used
- [ ] Foreign keys appropriate (cascade/restrict)
- [ ] Indexes added for any new query patterns
- [ ] No breaking changes (or flagged + handled)
- [ ] Schema changes committed alongside migration

## Real-time (if applicable)

- [ ] WebSocket events emit per `docs/reference/08-realtime.md`
- [ ] Cross-portal sync verified (admin sees client changes, etc.)
- [ ] Optimistic + real-time reconciliation per pattern
- [ ] Own-action deduplication (don't re-apply your own events)

## Tests

- [ ] Unit tests for any utils/hooks/services added
- [ ] Integration tests for new API endpoints
- [ ] E2E test for any new critical flow
- [ ] Edge cases covered (at least the top 3 from the plan)
- [ ] Permission denials tested
- [ ] All tests pass (paste output in PR)

## Verification

- [ ] Build passes (paste output)
- [ ] Lint passes (paste output)
- [ ] Typecheck passes (paste output)
- [ ] Format check passes
- [ ] Manually run through every flow in browser/sim — happy + edge
- [ ] Mobile responsiveness verified (real device or DevTools)
- [ ] Keyboard-only walkthrough successful

## Merge Hygiene

- [ ] Staged ONLY this module's files (no `git add .`)
- [ ] Commit message clear (`feat(<scope>): <summary>` style)
- [ ] PR description includes: what, why, test plan
- [ ] CI green on PR
- [ ] Preview environment looks right
- [ ] Self-reviewed the diff before requesting merge

## Post-Merge

- [ ] Production deploy succeeded
- [ ] Manually verified the feature in production
- [ ] No new Sentry errors after deploy
- [ ] Lesson captured (if non-obvious) in `memory/lessons.md`
- [ ] Backlog issue created for any deferred Medium findings

---

## The Discipline

If you can't check a box, either:
1. **Fix it** before merging, or
2. **Explicitly defer** with a backlog issue and rationale, or
3. **Explicitly drop** with a written reason and CJ's approval

Never silently skip. Silent skips are how production bugs ship.
