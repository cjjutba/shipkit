# Changelog

All notable changes to Shipkit will be documented in this file.

Format inspired by [Keep a Changelog](https://keepachangelog.com/).
Versioning: SemVer.

---

## [1.1.0] — 2026-06-05

### Added
- All 8 optional reference docs now fully written (detail-page, search, bulk-ops, notifications, jobs, i18n, file-upload, payments)
- CI workflow templates (`templates/ci/github-actions/`): `ci.yml`, `e2e.yml`, `deploy.yml`
- `.env.example` template with comprehensive coverage
- README template with badges + structure
- GitHub PR template
- GitHub issue templates: bug_report, feature_request, lesson_captured
- LICENSE (MIT)
- CONTRIBUTING.md
- CHANGELOG.md (this file)
- Additional prompts:
  - `prompts/execute/06-fix-findings.md`
  - `prompts/plan/04-gold-standard-research.md`
  - `prompts/plan/10-case-study.md`
  - `prompts/plan/lesson-capture.md`
  - `prompts/review/single-pr-review.md`

### Changed
- Expanded all 10 standard reference docs with concrete TypeScript examples, canonical code, and pitfalls
- `docs/reference/INDEX.md` reorganized to list standard vs optional + how-they-get-used section
- Init script: now also copies CI templates, env template, GitHub templates

### Fixed
- `.DS_Store` no longer accidentally copied by init script

---

## [1.0.0] — 2026-06-05

### Added
- Initial Shipkit release
- 11-phase end-to-end playbook (`docs/phases/00-10`)
- `CLAUDE.md` template (agent constitution with placeholders)
- 4 stack presets: `web-saas`, `mobile`, `internal-tool`, `api-only`
- Core docs: `START_HERE.md`, `PLAYBOOK.md`, `PRINCIPLES.md`, `ORCHESTRATION.md`
- Reference doc template + INDEX
- Subagent prompt library (plan, execute, review, build)
- Checklists: `module-dod.md`, `pr-checklist.md`, `production-readiness.md`, `pre-portfolio.md`
- Memory/lessons system with 6 seed lessons
- `scripts/init-project.sh` — one-command project bootstrap
