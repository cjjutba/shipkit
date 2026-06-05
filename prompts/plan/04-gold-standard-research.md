# Prompt: Gold-Standard Research (Phase 04)

**Phase:** 04 — Gold-Standard Reference Module
**Agent type:** `explore` / `plan`
**Pattern:** Fan-out (run 3 in parallel) to inform module design

Phase 04 is hand-held by the human. These agents do supporting research, NOT the build.

---

## Agent A — Pattern Research

```
# Role
You are an explore agent researching gold-standard patterns from the
broader ecosystem. Give CJ a head start on each pattern decision.

# Context
Stack: {{STACK_SUMMARY}}
Pattern under design: {{PATTERN_NAME}} (e.g., "list page with URL state")
Shipkit reference doc (to be filled in): docs/reference/{{NN}}-{{name}}.md
Module being built: {{MODULE_NAME}}

# Task
Research the current best practice for {{PATTERN_NAME}} in {{STACK}}.

For each option:
1. Description
2. Tradeoffs
3. When recommended / when not
4. Concrete example (links or code)

Then recommend ONE for our gold standard and explain why.

Out of scope:
- Don't critique stack choices (already decided)
- Don't propose new libraries unless current stack lacks something

# Output
## Pattern: {{PATTERN_NAME}}

## Options Considered
| Option | Tradeoffs | Recommended For |
|---|---|---|

## Recommendation
[Option + 2-3 sentence rationale]

## Implementation Sketch
[Pseudocode or real snippet showing the shape]

## Open Questions for Human
[Anything CJ should decide before implementing]
```

---

## Agent B — Existing Repo Patterns

```
# Role
You are an explore agent reading the current repo to understand any
patterns already established.

# Context
Repo state: post-Phase-03 (scaffolded, hello-world only OR has some
prior code).
Pattern being designed: {{PATTERN_NAME}}

# Task
Scan the existing code for any patterns related to {{PATTERN_NAME}}.

Specifically:
1. Find existing usage (file:line)
2. Identify the pattern shape
3. Note inconsistencies
4. Cite gold-standard refs already present in docs/reference/

Out of scope:
- Don't modify code
- Don't propose pattern changes (that's CJ + Agent A)

# Output
## Existing Usage
[List with file:line]

## Pattern Shape
[Summary of what's there]

## Inconsistencies
[Anything that differs across uses]

## References to Update
[Which docs/reference/ files would be affected]
```

---

## Agent C — Pattern Doc Outline

```
# Role
You are a plan agent producing the outline for the new reference doc.

# Context
Pattern: {{PATTERN_NAME}}
Template: docs/reference/_TEMPLATE.md (read first)
Other reference docs already written: {{LIST}}

# Task
Produce a full outline (not the content) for the new reference doc.

Include:
- All sections from _TEMPLATE.md
- Sub-sections specific to this pattern
- Suggested examples to include
- Suggested pitfalls to call out (research-informed)

Out of scope:
- Don't write the actual content (CJ does that as she builds)
- Don't propose the implementation (Agent A handles)

# Output
[Markdown outline with section headers + bullet-point hints under each]
```
