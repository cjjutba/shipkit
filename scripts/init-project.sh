#!/usr/bin/env bash
# Shipkit: Bootstrap a new project from the template.
#
# Usage:
#   init-project.sh <project-name> [stack-preset]
#
# Stack presets: web-saas (default) | mobile | internal-tool | api-only
#
# Environment:
#   PROJECTS_DIR  Where to create the project (default: $HOME/Projects)
#
# What it does:
#   1. Creates <PROJECTS_DIR>/<project-name>/
#   2. Copies CLAUDE.md, docs/, prompts/, checklists/, memory/, templates/
#      (CI workflows, env example, README template, GitHub templates)
#   3. Initializes git + first commit
#   4. Creates initial vision.md, STATE.md, README.md, .gitignore stubs
#   5. Prints next steps
#
# What it does NOT do:
#   - Install dependencies (Phase 03)
#   - Set up the tech stack (Phase 03)
#   - Make any tech decisions (Phase 02)

set -euo pipefail

# ----- Constants -----
readonly SHIPKIT_VERSION="1.1.0"
readonly SHIPKIT_ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
readonly PROJECTS_DIR="${PROJECTS_DIR:-$HOME/Projects}"

# Colors (skip if not a TTY)
if [ -t 1 ]; then
  readonly C_RESET="\033[0m"
  readonly C_BOLD="\033[1m"
  readonly C_BLUE="\033[34m"
  readonly C_GREEN="\033[32m"
  readonly C_YELLOW="\033[33m"
  readonly C_RED="\033[31m"
  readonly C_DIM="\033[2m"
else
  readonly C_RESET="" C_BOLD="" C_BLUE="" C_GREEN="" C_YELLOW="" C_RED="" C_DIM=""
fi

# ----- Helpers -----
log()  { printf "${C_BLUE}[shipkit]${C_RESET} %s\n" "$*"; }
ok()   { printf "${C_GREEN}  ✓${C_RESET} %s\n" "$*"; }
warn() { printf "${C_YELLOW}  ⚠${C_RESET} %s\n" "$*"; }
die()  { printf "${C_RED}ERROR:${C_RESET} %s\n" "$*" >&2; exit 1; }

# ----- Usage -----
usage() {
  cat <<EOF
${C_BOLD}Shipkit v${SHIPKIT_VERSION}${C_RESET} — bootstrap a new project

${C_BOLD}USAGE:${C_RESET}
  $0 <project-name> [stack-preset]

${C_BOLD}STACK PRESETS:${C_RESET}
  web-saas       (default) React + TS + Tailwind + NestJS/Hono + Postgres
  mobile         React Native + Expo (iOS + Android)
  internal-tool  Lean admin / ops dashboard stack
  api-only       Backend-only / public API

${C_BOLD}ENVIRONMENT:${C_RESET}
  PROJECTS_DIR   Where projects live (default: \$HOME/Projects)

${C_BOLD}EXAMPLES:${C_RESET}
  $0 my-cool-saas web-saas
  $0 my-mobile-app mobile
  PROJECTS_DIR=/work $0 client-project web-saas
EOF
  exit 1
}

# ----- Validate args -----
[ $# -lt 1 ] && usage

readonly PROJECT_NAME="$1"
readonly STACK_PRESET="${2:-web-saas}"
readonly PROJECT_DIR="$PROJECTS_DIR/$PROJECT_NAME"

# Validate project name (lowercase, alphanumeric + hyphens)
if ! [[ "$PROJECT_NAME" =~ ^[a-z0-9][a-z0-9-]*$ ]]; then
  die "Project name must be lowercase letters, digits, and hyphens (start with a letter or digit). Got: $PROJECT_NAME"
fi

# Validate stack preset
case "$STACK_PRESET" in
  web-saas|mobile|internal-tool|api-only) ;;
  *) die "Unknown stack preset: $STACK_PRESET. Valid: web-saas, mobile, internal-tool, api-only" ;;
esac

# Validate Shipkit root
[ -d "$SHIPKIT_ROOT/templates/claude-md" ] || die "Shipkit not found at $SHIPKIT_ROOT (expected templates/claude-md/)"

# Validate destination
[ -e "$PROJECT_DIR" ] && die "Path already exists: $PROJECT_DIR"

# Validate parent dir
mkdir -p "$PROJECTS_DIR" 2>/dev/null || die "Cannot create projects dir: $PROJECTS_DIR"

# ----- Bootstrap -----
echo ""
log "${C_BOLD}Bootstrapping ${PROJECT_NAME}${C_RESET} (preset: ${STACK_PRESET})"
log "Destination: ${PROJECT_DIR}"
echo ""

mkdir -p "$PROJECT_DIR"
cd "$PROJECT_DIR"

# CLAUDE.md
log "Copying CLAUDE.md template"
cp "$SHIPKIT_ROOT/templates/claude-md/CLAUDE.md" ./CLAUDE.md
ok "CLAUDE.md"

# Docs
log "Copying docs/"
mkdir -p docs/phases docs/reference docs/stacks docs/backlog
cp "$SHIPKIT_ROOT/docs/START_HERE.md"     docs/
cp "$SHIPKIT_ROOT/docs/PLAYBOOK.md"       docs/
cp "$SHIPKIT_ROOT/docs/PRINCIPLES.md"     docs/
cp "$SHIPKIT_ROOT/docs/ORCHESTRATION.md"  docs/
cp -R "$SHIPKIT_ROOT/docs/phases/."       docs/phases/
cp -R "$SHIPKIT_ROOT/docs/reference/."    docs/reference/
cp "$SHIPKIT_ROOT/docs/stacks/$STACK_PRESET.md" "docs/stacks/$STACK_PRESET.md"
# Symlink active-stack.md → chosen preset for easy reference
ln -sf "$STACK_PRESET.md" "docs/stacks/active-stack.md"
ok "$(find docs -type f | wc -l | xargs) doc files"

# Prompts
log "Copying prompts/"
cp -R "$SHIPKIT_ROOT/prompts" .
ok "$(find prompts -type f | wc -l | xargs) prompt templates"

# Checklists
log "Copying checklists/"
cp -R "$SHIPKIT_ROOT/checklists" .
ok "$(find checklists -type f | wc -l | xargs) checklists"

# Memory
log "Setting up memory/"
mkdir -p memory
cat > memory/lessons.md <<EOF
# Project Lessons (per-project, append-only)

Format per entry:

\`\`\`
## YYYY-MM-DD — Phase / Area — Short Title
**Context:** ...
**Lesson:** ...
**Action taken:** ...
**How to avoid in future:** ...
**Where this lives now:** ...
\`\`\`

Inherited Shipkit lessons: see your Shipkit checkout's memory/lessons.md

When project ends:
- Snapshot project-specific lessons to <shipkit>/memory/lessons-by-project/$PROJECT_NAME.md
- Promote universal lessons to <shipkit>/memory/lessons.md
EOF
ok "memory/lessons.md"

# Templates (CI, env, README, GitHub) — copy as-is, ready to drop in
log "Copying templates/"
mkdir -p .github/workflows .github/ISSUE_TEMPLATE
cp "$SHIPKIT_ROOT/templates/ci/github-actions/ci.yml"     .github/workflows/ci.yml
cp "$SHIPKIT_ROOT/templates/ci/github-actions/e2e.yml"    .github/workflows/e2e.yml
cp "$SHIPKIT_ROOT/templates/ci/github-actions/deploy.yml" .github/workflows/deploy.yml
cp "$SHIPKIT_ROOT/templates/github/pull_request_template.md" .github/pull_request_template.md
cp -R "$SHIPKIT_ROOT/templates/github/ISSUE_TEMPLATE/." .github/ISSUE_TEMPLATE/
cp "$SHIPKIT_ROOT/templates/env/.env.example" .env.example
ok "CI workflows + .env.example + GitHub templates"

# vision.md stub
log "Creating vision.md stub"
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
ok "vision.md"

# STATE.md (Phase 00)
log "Creating docs/STATE.md (Phase 00)"
cat > docs/STATE.md <<EOF
# Project State

**Project:** $PROJECT_NAME
**Stack preset:** $STACK_PRESET
**Started:** $(date +%Y-%m-%d)
**Current phase:** 00 — Validation & Scoping
**Bootstrapped from Shipkit:** v$SHIPKIT_VERSION

## Next Steps
1. Fill in vision.md (yourself, no agents)
2. Read docs/phases/00-validation.md
3. When vision.md is locked, update STATE.md and move to Phase 01

## Phase History
- $(date +%Y-%m-%d): Project bootstrapped from Shipkit v$SHIPKIT_VERSION (preset: $STACK_PRESET)
EOF
ok "docs/STATE.md"

# README stub
log "Creating README.md stub"
cat > README.md <<EOF
# $PROJECT_NAME

> Phase 00 — Validation. See docs/STATE.md for current status.

## Stack
$STACK_PRESET (see docs/stacks/active-stack.md, fill in docs/tech-stack.md during Phase 02)

## Run Locally
_To be filled in during Phase 03 (Scaffold)._

## Live Demo
_To be filled in during Phase 09 (Deploy)._

## Built With
[Shipkit](https://github.com/cjjutba/shipkit) v$SHIPKIT_VERSION — end-to-end product engineering playbook by [CJ Jutba](https://github.com/cjjutba).
EOF
ok "README.md"

# .gitignore stub
log "Creating .gitignore stub"
cat > .gitignore <<'EOF'
# OS
.DS_Store
Thumbs.db

# Editors
.vscode/
.idea/
*.swp

# Dependencies (Phase 03 fills the rest)
node_modules/

# Env (NEVER commit)
.env
.env.local
.env.*.local

# Build output
dist/
build/
.next/
.turbo/
.cache/
.vercel/
.expo/

# Logs
*.log
npm-debug.log*
pnpm-debug.log*

# Coverage
coverage/

# IDE / OS
*.suo
*.user
EOF
ok ".gitignore"

# Initial git commit
log "Initializing git"
git init -q
git add CLAUDE.md docs/ prompts/ checklists/ memory/ .github/ .env.example vision.md README.md .gitignore
git -c user.email="bootstrap@shipkit.local" -c user.name="Shipkit Bootstrap" commit -q -m "chore: bootstrap from Shipkit v$SHIPKIT_VERSION (preset: $STACK_PRESET)

Phase 00 — Validation starting. See docs/STATE.md.

This commit contains:
- CLAUDE.md (agent constitution)
- docs/ (playbook, principles, orchestration, phases, reference patterns, $STACK_PRESET stack preset)
- prompts/ (agent prompt library)
- checklists/ (DoD, PR, production, portfolio)
- memory/ (lessons starter)
- .github/ (CI workflows, PR + issue templates)
- .env.example
- vision.md (Phase 00 task)"
ok "git initialized + first commit"

# ----- Done -----
echo ""
printf "${C_GREEN}${C_BOLD}━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━${C_RESET}\n"
printf "${C_GREEN}${C_BOLD}  ✓ ${PROJECT_NAME} bootstrapped${C_RESET}\n"
printf "${C_GREEN}${C_BOLD}━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━${C_RESET}\n"
echo ""
printf "  Location:    ${C_BOLD}%s${C_RESET}\n" "$PROJECT_DIR"
printf "  Stack:       %s\n" "$STACK_PRESET"
printf "  Phase:       00 — Validation\n"
printf "  Shipkit:     v%s\n" "$SHIPKIT_VERSION"
echo ""
printf "${C_BOLD}NEXT STEPS:${C_RESET}\n"
echo ""
printf "  ${C_DIM}1.${C_RESET} cd %s\n" "$PROJECT_DIR"
echo ""
printf "  ${C_DIM}2.${C_RESET} Open in Claude Code (or your AI coding tool)\n"
echo ""
printf "  ${C_DIM}3.${C_RESET} Fill in ${C_BOLD}vision.md${C_RESET} YOURSELF (no agents).\n"
printf "     See ${C_BOLD}docs/phases/00-validation.md${C_RESET} for instructions.\n"
echo ""
printf "  ${C_DIM}4.${C_RESET} When vision.md is locked:\n"
printf "     - Update ${C_BOLD}docs/STATE.md${C_RESET} → Phase 01\n"
printf "     - Open ${C_BOLD}docs/phases/01-specification.md${C_RESET}\n"
printf "     - Agents now enter the picture\n"
echo ""
printf "${C_DIM}Read first: docs/PLAYBOOK.md (the system) + docs/PRINCIPLES.md (the rules)${C_RESET}\n"
printf "${C_DIM}For Claude Code session start: docs/START_HERE.md${C_RESET}\n"
echo ""
printf "${C_BOLD}${C_BLUE}Stay disciplined. Skip no phases. Capture every lesson.${C_RESET}\n"
echo ""
