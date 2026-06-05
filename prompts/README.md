# Shipkit Subagent Prompt Library

Reusable subagent prompts. Each is a template — replace `{{PLACEHOLDERS}}` per use.

## Structure

```
prompts/
├── plan/        # Research and planning agents (read-only)
├── build/       # Build orchestration (parent-level guidance, not subagent prompts)
├── execute/     # Execute agents (with write access)
└── review/      # Specialist Council review agents
```

## How to Use

1. Pick the prompt that matches your phase + task
2. Copy the prompt content
3. Replace `{{PLACEHOLDERS}}`
4. Paste into a `subagent` tool call with the right `agentType`

## The Prompt Contract Shape

Every prompt follows the 5-part contract:

1. **Role** — who they are, mindset
2. **Context** — what they need to know
3. **Task** — what to do, with boundaries
4. **Method** — optional approach guidance
5. **Output** — exact shape of what to return

## Output Schema Discipline

Every prompt specifies the EXACT output schema. This is non-negotiable. Parent synthesis depends on it.
