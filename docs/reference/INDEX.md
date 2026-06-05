# `docs/reference/` Index

The gold-standard patterns. Created during Phase 04 of every project. Used by every subsequent module.

Each doc is self-contained: pattern + canonical code + checklist + pitfalls.

---

## Standard Patterns (always present)

| # | File | Pattern | Required |
|---|---|---|---|
| 01 | [01-create-page.md](./01-create-page.md) | Create / new entity flow | Yes |
| 02 | [02-list-page.md](./02-list-page.md) | List view (index) | Yes |
| 03 | [03-forms.md](./03-forms.md) | Form patterns + validation | Yes |
| 04 | [04-mutations.md](./04-mutations.md) | Create/update/delete + optimistic UI | Yes |
| 05 | [05-error-handling.md](./05-error-handling.md) | Errors at every layer | Yes |
| 06 | [06-states.md](./06-states.md) | Loading / empty / error / skeleton | Yes |
| 07 | [07-rbac.md](./07-rbac.md) | Permissions / RBAC | If RBAC needed |
| 08 | [08-realtime.md](./08-realtime.md) | Real-time sync (WebSocket / SSE) | If real-time |
| 09 | [09-tests.md](./09-tests.md) | Test patterns at every layer | Yes |
| 10 | [10-accessibility.md](./10-accessibility.md) | A11y patterns (WCAG 2.1 AA) | Yes |

## Optional Patterns (add as needed per project)

| # | File | Pattern | When |
|---|---|---|---|
| 11 | [11-detail-page.md](./11-detail-page.md) | Entity detail / view | When detail has non-trivial logic |
| 12 | [12-search.md](./12-search.md) | Search (Cmd+K palette, results page) | When search is a major feature |
| 13 | [13-bulk-operations.md](./13-bulk-operations.md) | Bulk select + act | When users routinely act on N items |
| 14 | [14-notifications.md](./14-notifications.md) | In-app + email + push notifications | When you need to alert users async |
| 15 | [15-jobs.md](./15-jobs.md) | Background jobs (BullMQ) | When work is slow / periodic |
| 16 | [16-i18n.md](./16-i18n.md) | Internationalization | When multi-language now or likely |
| 17 | [17-file-upload.md](./17-file-upload.md) | File uploads (direct-to-S3) | When users upload files |
| 18 | [18-payments.md](./18-payments.md) | Stripe billing + subscriptions | When you charge money |

---

## Template

To add a new pattern doc: copy [_TEMPLATE.md](./_TEMPLATE.md) → `NN-<pattern>.md` → fill in.

---

## How These Docs Get Used

**Agents:** Required reading before any task touching the pattern. The Specialist Council reviewer for "pattern compliance" diffs your work against the relevant reference.

**Humans (CJ):** The map of how this codebase works. If you can't remember where a pattern lives, scan the index.

**New collaborators:** Onboarding doc. They read these to understand "how we work here" before reading code.

---

## Per-Project Customization

Reference docs are a SHARED STARTING POINT. Each project adapts them as Phase 04 unfolds:

- Fill in `<<MODULE_NAME>>` placeholders with the project's reference module name
- Add project-specific examples and file paths
- Add patterns to the "When to deviate" section as you discover legitimate cases
- Update from `memory/lessons.md` over time

The structure is consistent (Purpose → Pattern → Checklist → Pitfalls); the specifics evolve per project.

---

## Promotion Path (lessons → Shipkit)

When a project discovers a pattern improvement worth keeping:

1. Update the project's `docs/reference/NN-*.md` first (immediate use)
2. If universal: backport to Shipkit's reference doc (`~/Projects/shipkit/docs/reference/NN-*.md`)
3. Note in Shipkit `CHANGELOG.md` what changed and why
4. Future projects inherit the improvement automatically via init script

This is how Shipkit gets sharper with every project.
