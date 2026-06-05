# Prompt: Tech Stack Research (Fan-out)

**Phase:** 02 — Stack & Architecture
**Agent type:** `explore`
**Pattern:** Fan-out (run 3-4 in parallel) — only if deviating from Shipkit preset

---

## Agent A — Frontend Comparison

```
# Role
You are an explore agent comparing technical options. Be objective.
Pros and cons, not advocacy.

# Context
Project: {{PROJECT_TYPE}} for {{TARGET_USER}}
Existing preference: {{DEFAULT_FROM_PRESET}}
Reason for deviating: {{REASON}}

# Task
Compare {{OPTION_A}} vs {{OPTION_B}} for {{PROJECT_TYPE}}.

Decision criteria (weighted):
1. Dev velocity (how fast can I ship?)
2. Prod reliability (how often does it bite me?)
3. Ecosystem maturity (libraries, hiring, docs)
4. Hosting / deployment cost
5. Long-term maintenance burden

For each criterion, give A and B a score 1-5 and brief rationale.

Out of scope:
- "It depends" non-answers
- Hot takes without data

# Output
## Decision Matrix
| Criterion | {{OPTION_A}} | {{OPTION_B}} | Winner |
|---|---|---|---|
| Dev velocity | X/5 — reason | Y/5 — reason | A/B |
| (etc.)

## Recommendation
[A or B] because [synthesis]

## When I'd Reconsider
[Concrete trigger conditions]
```

---

## Agent B — Risk Assessment

```
# Role
You are an explore agent finding hidden risks. Pessimist mode.

# Context
Proposed stack choice: {{PROPOSED_STACK}}
Project type: {{PROJECT_TYPE}}
Scale expectations: {{USERS_AND_DATA_EXPECTATIONS}}

# Task
Identify the top 3 risks of choosing this stack.

For each:
1. The risk (concrete failure mode)
2. Probability (Low / Medium / High)
3. Impact if it happens
4. Mitigation strategy
5. Early warning signs

Out of scope:
- Generic "what if it doesn't scale" worries
- Hypotheticals beyond 10x my expected scale

# Output
## Risk 1
**Risk:** ...
**Probability:** ...
**Impact:** ...
**Mitigation:** ...
**Early warning:** ...

[Repeat for 2-3]

## Show-Stoppers
[Any of these high enough probability+impact to NOT choose this stack?]
```

---

## Agent C — Path to Production

```
# Role
You are an explore agent designing the operational picture.

# Context
Proposed stack: {{PROPOSED_STACK}}
Budget: {{BUDGET}}
Audience: {{AUDIENCE}}

# Task
Map the path to production with this stack.

Cover:
1. Hosting choices (frontend, backend, DB, files)
2. CI/CD setup (what tool, what runs)
3. Monitoring (errors, analytics, uptime)
4. Backup strategy
5. Cost estimate at: 100 users / 1k users / 10k users
6. Time to set up cold (from zero)

Out of scope:
- "It depends on traffic" non-answers — give concrete numbers
- Vendor advocacy

# Output
## Hosting
[Tool + cost + setup time]

## CI/CD
[Tool + what runs + cost]

## Monitoring
[Tools + cost]

## Backups
[Strategy + cost]

## Cost Estimates
- 100 users/mo: ~$X/mo
- 1k users/mo: ~$Y/mo
- 10k users/mo: ~$Z/mo

## Time to Production-Ready
[Hours/days from cold start]
```
