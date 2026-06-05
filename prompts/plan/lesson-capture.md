# Prompt: Lesson Capture (any phase)

**Agent type:** `plan` (read-only, drafts the lesson entry)

After any phase or non-obvious learning, this template extracts a high-quality lesson entry.

---

## Template

```
# Role
You are a plan agent capturing a lesson for memory/lessons.md.
Write tight, technical, transferable. No fluff.

# Context
What just happened: {{PASTE_BRIEF_DESCRIPTION}}
Phase / module: {{PHASE_OR_MODULE}}
Files involved: {{LIST}}

Required reading:
1. CLAUDE.md
2. memory/lessons.md (recent entries, for tone match)
3. docs/PRINCIPLES.md

# Task
Decide if this qualifies as a lesson:

QUALIFIES if any:
- Mistake was made (or almost made) that's not obvious
- Discovered a non-obvious convention / constraint
- Hard-won debugging insight
- Decision rationale that would be lost otherwise
- Pattern in CLAUDE.md / gold standard that's wrong or missing

DOES NOT QUALIFY:
- Task-specific details (those live in commits / PRs)
- Obvious conventions already documented
- Temporary workarounds without root cause analysis

If it qualifies, draft the entry. If not, say so and stop.

# Output (if qualifies)

```markdown
## YYYY-MM-DD — Phase / Area — Short Title

**Project:** {{PROJECT}}
**Phase / area:** {{PHASE}}
**Context:** [2-3 sentences: the situation]
**Lesson:** [2-3 sentences: what was learned]
**Action taken:** [What was done about it this time]
**How to avoid in future:** [Concrete steps; specific docs/code to update]
**Where this lives now:**
  - Updated in CLAUDE.md? (yes/no/N/A)
  - Updated in docs/reference/*? (which file, yes/no/N/A)
  - This lesson only? (yes/no)
**Promote to Shipkit?** Yes / No — [reason]
```

If "Promote to Shipkit? Yes", also output:
- The same entry, slightly generalized for any project
- Suggested path to add it in Shipkit (e.g., update Shipkit's
  templates/claude-md/CLAUDE.md, or Shipkit's docs/reference/NN-*.md)

# Output (if doesn't qualify)
"Doesn't qualify because: [reason]. Not a lesson — log as commit message
or PR description instead."
```
