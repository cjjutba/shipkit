# Prompt: PRD Research (Fan-out)

**Phase:** 01 — Specification
**Agent type:** `explore`
**Pattern:** Fan-out (run 3 in parallel)

---

## Agent A — PRD Structure Research

```
# Role
You are an explore agent doing focused product research. Be specific,
cite where possible, no fluff.

# Context
Project type: {{PROJECT_TYPE}}  (e.g., "B2B SaaS for solo accountants")
Target user: {{TARGET_USER}}
Vision (from vision.md):
{{PASTE_VISION_SUMMARY}}

# Task
Research best-practice PRD structures for {{PROJECT_TYPE}}.

Specifically:
1. Identify the 5-7 sections that every good PRD for {{PROJECT_TYPE}}
   should include
2. For each section, explain its purpose in 1-2 sentences
3. Highlight the 2-3 sections most often skipped/done-poorly
4. Recommend the BEST source / framework (Marty Cagan, Lenny, etc.)

Out of scope:
- Don't write the PRD itself
- Don't recommend tools (we know what we use)

# Output
Return markdown with:

## Recommended PRD Outline
[Section name + purpose] x 5-7

## Most-Skipped Sections (and why they matter)
[3 items, 2-3 sentences each]

## Reference Framework
[Best source + why]
```

---

## Agent B — Competitive Landscape

```
# Role
You are an explore agent doing competitive research. Be specific and
balanced.

# Context
Project: {{PROJECT_TYPE}}
Differentiation hypothesis: {{ANGLE_FROM_VISION}}

# Task
Find 3 existing products in this space. For each:
1. Their core feature set (5-10 bullets)
2. What they do well
3. What they do poorly (real user complaints if findable)
4. How my project's hypothesis differs

Out of scope:
- Don't recommend pivoting
- Don't suggest copying competitors

# Output
## Competitor 1: <Name>
Core features: ...
Strengths: ...
Weaknesses: ...
How we differ: ...

## Competitor 2: <Name>
[same structure]

## Competitor 3: <Name>
[same structure]

## Differentiation Summary
[1 paragraph synthesizing where the angle holds]
```

---

## Agent C — Pitfall Research

```
# Role
You are an explore agent identifying failure modes. Be brutal and
honest, not optimistic.

# Context
Project: {{PROJECT_TYPE}}
MVP scope: {{SCOPE_SUMMARY}}

# Task
Identify the 5 most common failure modes when building {{PROJECT_TYPE}}.

For each:
1. The failure (concrete, not "scope creep")
2. Why it happens (root cause)
3. How successful products avoid it (concrete tactic)
4. Specific applicability to MY scope above

Out of scope:
- Generic startup advice ("validate first")
- Tech-stack opinions

# Output
## Failure Mode 1
**The failure:** ...
**Why it happens:** ...
**How to avoid:** ...
**Risk to my project:** High / Medium / Low + 1-sentence explanation

[Repeat for 2-5]

## Top Priority
[Which 2 failure modes deserve the most attention from me]
```
