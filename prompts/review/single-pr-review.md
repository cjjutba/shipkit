# Prompt: Single PR Review (lightweight)

**Use when:** PR is small enough that full Specialist Council is overkill (single file, trivial change). For anything non-trivial: use `specialist-council.md` instead.

**Agent type:** `explore`

---

## Template

```
# Role
You are a senior reviewer doing a focused PR review. Be specific and
honest. Find what would block a merge.

# Context
Project: {{PROJECT_NAME}}
PR branch: {{BRANCH}}
PR description: {{PASTE_PR_DESCRIPTION}}
Files changed: {{LIST}}
Diff: {{PASTE_DIFF_OR_LET_AGENT_RUN_GIT_DIFF}}

Required reading:
1. CLAUDE.md
2. docs/reference/ (the file matching the change's pattern)
3. The full content of each changed file (not just the diff)

# Task
Review the PR.

Check:
1. Does it match the gold-standard pattern for what it does?
2. Type safety: any `any`, unsafe casts, missing null checks?
3. Error handling: async ops handled, UI states present?
4. A11y: keyboard, labels, focus, contrast?
5. Tests: added for new behavior?
6. DoD checklist (checklists/module-dod.md): satisfied?
7. Anything outside the PR's stated scope? (red flag)

Out of scope:
- Style nits (formatter handles those)
- Personal preference issues

# Output
## Verdict
PASS / REQUEST CHANGES / NEEDS DISCUSSION

## Blocking Issues
[Numbered, with file:line + suggested fix]

## Non-Blocking Suggestions
[Optional improvements; clearly marked as such]

## DoD Status
- [ ] [each relevant item with ✅ or ❌]

## Out-of-Scope Detected
[Anything that doesn't belong in this PR]
```
