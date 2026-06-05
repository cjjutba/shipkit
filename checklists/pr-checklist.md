# Pull Request Checklist

Copy this into every PR description.

---

## What

<1-2 sentences: what this PR does>

## Why

<Link to module spec in docs/backlog/, link to issue if applicable>

## Files

- `path/to/file.ext` — what it does (new / modified)
- `path/to/file.ext` — what it does (new / modified)

## DoD

See `checklists/module-dod.md`. Specifically confirming:

- [ ] Build / lint / typecheck / tests all pass
- [ ] Manually verified in browser/sim
- [ ] Keyboard-only walkthrough successful
- [ ] Specialist Council reviewed (or N/A — explain)
- [ ] Mirrors gold-standard patterns (cite key references)
- [ ] No `any`, no `console.log`, no `TODO` without tracked issue
- [ ] Only this module's files staged
- [ ] Migration file present (if schema changed) and idempotent

## Test Plan

<How to verify this works. Be specific:>
1. Navigate to /path
2. Do X
3. Expect Y
4. Try edge case: ...

## Screenshots / Recording

<Drop screenshots or a Loom for UI changes>

## Deviations from Gold Standard (if any)

<Explain any deviation and why it was necessary. None expected for most PRs.>

## Deferred Findings

<List any Medium findings deferred + backlog issue links>

## Risks

<Anything potentially risky about this change>

---

**Reviewer:** focus on the diff being scoped, patterns being followed, and DoD being honest.
