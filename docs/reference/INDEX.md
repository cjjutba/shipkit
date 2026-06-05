# `docs/reference/` Index

The gold-standard patterns established during Phase 04, used by every subsequent module.

## Standard Pattern Files

| # | File | Pattern | Required? |
|---|---|---|---|
| 01 | `01-create-page.md` | Create / new entity flow | Yes |
| 02 | `02-list-page.md` | List view (index page) | Yes |
| 03 | `03-forms.md` | Form patterns + validation | Yes |
| 04 | `04-mutations.md` | Create/update/delete + optimistic UI | Yes |
| 05 | `05-error-handling.md` | Error handling at every layer | Yes |
| 06 | `06-states.md` | Loading / empty / error / skeleton states | Yes |
| 07 | `07-rbac.md` | Permissions / RBAC | If RBAC in product |
| 08 | `08-realtime.md` | Real-time sync (WebSocket/SSE) | If real-time |
| 09 | `09-tests.md` | Test patterns at every layer | Yes |
| 10 | `10-accessibility.md` | A11y patterns | Yes |

## Optional Additional Patterns (add as needed)

| Pattern | When |
|---|---|
| `11-detail-page.md` | When detail views have non-trivial logic |
| `12-search.md` | When search/filter is a major feature |
| `13-bulk-operations.md` | When bulk select+act is a feature |
| `14-notifications.md` | When in-app notifications exist |
| `15-jobs.md` | When background jobs are used |
| `16-i18n.md` | When the app is internationalized |
| `17-file-upload.md` | When file uploads are non-trivial |
| `18-payments.md` | When billing/payments are integrated |

## How to Add a New Reference Doc

1. Copy `_TEMPLATE.md` to `NN-<pattern-name>.md`
2. Fill in every section
3. Cite specific file:line in your reference module
4. Add to this INDEX
5. Update CLAUDE.md's Quick Pattern Lookup table

## How to Update an Existing Reference Doc

1. Make the change in the pattern doc
2. Refactor the reference module to match
3. Bump the "Last Updated" date
4. Note in `memory/lessons.md` what changed and why
5. Audit existing modules built on the old pattern (decide: refactor or leave)
