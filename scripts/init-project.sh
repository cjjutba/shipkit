#!/usr/bin/env bash
# Shipkit: Bootstrap a new project from the template.
#
# Usage:
#   ~/Projects/shipkit/scripts/init-project.sh <project-name> [stack-preset]
#
# Stack presets: web-saas (default) | mobile | internal-tool | api-only
#
# What it does:
#   1. Creates a new directory <project-name>
#   2. Copies CLAUDE.md, docs/, prompts/, checklists/, memory/ from Shipkit
#   3. Initializes git
#   4. Creates initial vision.md stub
#   5. Creates docs/STATE.md (Phase 00)
#   6. Prints next steps
#
# It does NOT:
#   - Install dependencies (that's Phase 03)
#   - Set up the tech stack (that's Phase 02/03)
#   - Make any other tech decisions (you do those)

set -euo pipefail

# ----- Config -----
SHIPKIT_ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
PROJECTS_DIR="${PROJECTS_DIR:-$HOME/Projects}"

# ----- Helpers -----
die() { echo "ERROR: $*" >&2; exit 1; }
log() { echo "[shipkit] $*"; }

# ----- Args -----
if [ $# -lt 1 ]; then
  cat <<EOF
Usage: $0 <project-name> [stack-preset]

Stack presets:
  web-saas       (default) — React + Tailwind + NestJS/Hono + Postgres
  mobile         — React Native + Expo
  internal-tool  — Lean admin/ops stack
  api-only       — Backend-only / public API

Example:
  $0 my-cool-saas web-saas
EOF
  exit 1
fi

PROJECT_NAME="$1"
STACK_PRESET="${2:-web-saas}"
PROJECT_DIR="$PROJECTS_DIR/$PROJECT_NAME"

# Validate stack preset
case "$STACK_PRESET" in
  web-saas|mobile|internal-tool|api-only) ;;
  *) die "Unknown stack preset: $STACK_PRESET. Valid: web-saas, mobile, internal-tool, api-only" ;;
esac

# Validate Shipkit root
[ -d "$SHIPKIT_ROOT/templates/claude-md" ] || die "Shipkit template not found at $SHIPKIT_ROOT"

# Validate destination
[ -d "$PROJECT_DIR" ] && die "Directory already exists: $PROJECT_DIR"

# ----- Create project -----
log "Creating project: $PROJECT_DIR"
log "Stack preset: $STACK_PRESET"
mkdir -p "$PROJECT_DIR"
cd "$PROJECT_DIR"

# ----- Copy Shipkit artifacts -----
log "Copying CLAUDE.md template..."
cp "$SHIPKIT_ROOT/templates/claude-md/CLAUDE.md" ./CLAUDE.md

log "Copying docs (phases, reference template, principles, orchestration)..."
mkdir -p docs/phases docs/reference docs/stacks docs/backlog
cp "$SHIPKIT_ROOT/docs/START_HERE.md" docs/
cp "$SHIPKIT_ROOT/docs/PLAYBOOK.md" docs/
cp "$SHIPKIT_ROOT/docs/PRINCIPLES.md" docs/
cp "$SHIPKIT_ROOT/docs/ORCHESTRATION.md" docs/
cp -R "$SHIPKIT_ROOT/docs/phases/." docs/phases/
cp "$SHIPKIT_ROOT/docs/reference/_TEMPLATE.md" docs/reference/
cp "$SHIPKIT_ROOT/docs/reference/INDEX.md" docs/reference/
cp "$SHIPKIT_ROOT/docs/stacks/$STACK_PRESET.md" docs/stacks/active-stack.md
cp "$SHIPKIT_ROOT/docs/stacks/$STACK_PRESET.md" "docs/stacks/$STACK_PRESET.md"

log "Copying prompts..."
cp -R "$SHIPKIT_ROOT/prompts" .

log "Copying checklists..."
cp -R "$SHIPKIT_ROOT/checklists" .

log "Setting up memory/ ..."
mkdir -p memory
cat > memory/lessons.md <<'EOF'
# Project Lessons (per-project, append-only)

Format per entry:

```
## YYYY-MM-DD — Phase / Area — Short Title
**Context:** ...
**Lesson:** ...
**Action taken:** ...
**How to avoid in future:** ...
**Where this lives now:** ...
```

Inherited Shipkit lessons: ~/Projects/shipkit/memory/lessons.md

When project ends:
- Snapshot project-specific lessons to ~/Projects/shipkit/memory/lessons-by-project/<project>.md
- Promote universal lessons to ~/Projects/shipkit/memory/lessons.md
EOF

# ----- Stub vision.md -----
log "Creating vision.md stub (you fill this in during Phase 00)..."
cat > vision.md <<EOF
# $PROJECT_NAME — Vision

> **Phase 00 task:** Fill this in YOURSELF (no agents). See docs/phases/00-validation.md.

## Pitch
<One sentence: A [type of app] for [user] that does [core value] differently because [unique angle].>

## The User
<Concrete persona, jobs-to-be-done>

## Why This Exists
<2-3 sentences: the problem, the angle>

## Core Flows (v1)
1.
2.
3.

## Minimum Scope (v1)
-

## The No-List (NOT in v1)
-
-
-
-
-

## Definition of Done
- [ ]
- [ ]
- [ ]

## Constraints
- Time budget:
- Cost budget:
- Audience: portfolio | client | internal

## Risks (top 3)
1.
2.
3.
EOF

# ----- STATE.md (Phase 00 starting state) -----
log "Creating docs/STATE.md (Phase 00)..."
cat > docs/STATE.md <<EOF
# Project State

**Project:** $PROJECT_NAME
**Stack preset:** $STACK_PRESET
**Started:** $(date +%Y-%m-%d)
**Current phase:** 00 — Validation & Scoping

## Next Steps
1. Fill in vision.md (yourself, no agents)
2. Read docs/phases/00-validation.md
3. When vision.md is locked, update this STATE.md and move to Phase 01

## Phase History
- $(date +%Y-%m-%d): Project bootstrapped from Shipkit (preset: $STACK_PRESET)
EOF

# ----- README stub -----
log "Creating README.md stub..."
cat > README.md <<EOF
# $PROJECT_NAME

> Currently in Phase 00. Read docs/STATE.md for current status.

## What This Is
<Fill in after Phase 01>

## Stack
<Fill in after Phase 02. Preset: $STACK_PRESET>

## Run Locally
<Fill in after Phase 03>

## Live Demo
<Fill in after Phase 09>

## Built With
[Shipkit](~/Projects/shipkit) — CJ Jutba's reusable end-to-end product engineering playbook.
EOF

# ----- gitignore stub -----
log "Creating .gitignore stub..."
cat > .gitignore <<'EOF'
# To be expanded per stack in Phase 03
node_modules/
.env
.env.local
.env.*.local
dist/
build/
.DS_Store
.vscode/
.idea/
*.log
coverage/
.turbo/
.next/
.cache/
.vercel/
.expo/
EOF

# ----- Init git -----
log "Initializing git..."
git init -q
git add CLAUDE.md docs/ prompts/ checklists/ memory/ vision.md README.md .gitignore
git commit -q -m "chore: bootstrap from Shipkit (preset: $STACK_PRESET)

Phase 00 — Validation starting. See docs/STATE.md."

# ----- Final output -----
cat <<EOF

==========================================
  Project bootstrapped: $PROJECT_NAME
==========================================

Location: $PROJECT_DIR
Stack preset: $STACK_PRESET
Phase: 00 — Validation

NEXT STEPS:

  1. cd $PROJECT_DIR

  2. Open the project in Claude Code

  3. Fill in vision.md YOURSELF (no agents). See docs/phases/00-validation.md.

  4. When vision.md is locked:
       - Update docs/STATE.md → Phase 01
       - Open docs/phases/01-specification.md
       - Agents now enter the picture

The Shipkit playbook is at docs/PLAYBOOK.md.
The principles you'll be held to are at docs/PRINCIPLES.md.
The entry point for Claude Code is docs/START_HERE.md.

Stay disciplined. Skip no phases. Capture every lesson.

EOF
