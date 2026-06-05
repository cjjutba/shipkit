# {{PROJECT_NAME}}

> {{ONE_SENTENCE_PITCH}}

[![CI](https://github.com/{{OWNER}}/{{REPO}}/actions/workflows/ci.yml/badge.svg)](https://github.com/{{OWNER}}/{{REPO}}/actions/workflows/ci.yml)
[![Lighthouse](https://img.shields.io/badge/Lighthouse-90+-brightgreen)](#)
[![License](https://img.shields.io/badge/license-MIT-blue)](LICENSE)

**Live demo:** [{{LIVE_URL}}]({{LIVE_URL}})

---

## What This Is

{{PARAGRAPH_DESCRIBING_THE_APP}}

### Screenshots

<!-- Add 3-5 screenshots from production -->

![Hero]({{SCREENSHOT_HERO_URL}})

## Stack

- **Frontend:** {{FRONTEND_STACK}}
- **Backend:** {{BACKEND_STACK}}
- **Database:** {{DB}}
- **Hosting:** {{HOSTING}}
- **Built with:** [Shipkit](https://github.com/cjjutba/shipkit) — CJ's end-to-end playbook

Full details in [`docs/tech-stack.md`](docs/tech-stack.md).

## Running Locally

### Prerequisites

- Node 20+
- pnpm 9+
- PostgreSQL 16
- (optional) Redis 7 if using cache/queue

### Setup

```bash
# Clone
git clone https://github.com/{{OWNER}}/{{REPO}}.git
cd {{REPO}}

# Install
pnpm install

# Copy env, fill in values
cp .env.example .env

# Run migrations
pnpm migrate:dev

# (optional) Seed test data
pnpm seed

# Start dev server
pnpm dev
```

App at <http://localhost:3000>, API at <http://localhost:3001>.

### Test User

After seed: `user@example.com` / `password123` (dev only)

## Available Scripts

| Script | What it does |
|---|---|
| `pnpm dev` | Start frontend + backend in dev |
| `pnpm build` | Production build |
| `pnpm lint` | Lint everything |
| `pnpm typecheck` | TypeScript check |
| `pnpm test` | Unit + integration tests |
| `pnpm test:e2e` | Playwright end-to-end |
| `pnpm migrate:dev` | Run pending migrations (dev) |

## Project Structure

```
.
├── apps/
│   ├── web/      # Frontend
│   └── api/      # Backend
├── packages/     # Shared (if monorepo)
├── docs/         # PRD, architecture, gold-standard reference patterns
├── prompts/      # Agent prompt library (from Shipkit)
├── checklists/   # DoD, PR, production-readiness
├── memory/       # Lessons learned
└── CLAUDE.md     # Agent constitution (read before any agent work)
```

Architecture overview: [`docs/architecture.md`](docs/architecture.md).

## Deployment

Production auto-deploys on merge to `main` via GitHub Actions ([`.github/workflows/deploy.yml`](.github/workflows/deploy.yml)).

Operational runbooks: `docs/ops/`.

## Contributing

This is {{PUBLIC|CLIENT|PERSONAL}} project. {{CONTRIBUTION_NOTES}}

## License

{{LICENSE}}

## Acknowledgments

Built with the [Shipkit](https://github.com/cjjutba/shipkit) playbook by [CJ Jutba](https://github.com/cjjutba).
