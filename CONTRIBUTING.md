# Contributing to Shipkit

Shipkit is primarily CJ Jutba's personal product-engineering playbook. It's MIT-licensed and you're welcome to fork it, copy from it, and adapt it to your own workflow.

That said: if you find a real improvement that would help others, PRs are welcome.

---

## What Makes a Good Shipkit Contribution

Shipkit's value is in its **opinions and discipline**, not its breadth. Good contributions:

- ✅ Add a lesson that's hard-won and universal (from a real shipped project)
- ✅ Tighten a checklist with a concrete pitfall caught in production
- ✅ Add a stack preset for a workflow not yet covered
- ✅ Add an optional reference doc for a pattern many projects need
- ✅ Fix a typo, broken link, or unclear sentence
- ✅ Improve an agent prompt with measurable better outputs

What's not a great fit:

- ❌ "What if we also support [X stack]?" — bloats the surface; fork instead
- ❌ Generic "best practices" without specific war stories
- ❌ Tooling switches that don't materially improve outcomes
- ❌ "Modernizing" working patterns just to use new libraries

---

## Process

1. **Open an issue first** for anything bigger than a typo. Describe the problem, your proposed fix, and why it's a fit.
2. **Fork + branch** off `main`. Branch name: `improve/<short-desc>` or `fix/<short-desc>`.
3. **Keep PRs small and focused.** One change per PR. Easier to review, easier to revert.
4. **Update relevant docs.** If you change a phase, update the phase doc. If you add a reference, update the INDEX.
5. **Bump CHANGELOG.md** with what changed. Follow the existing format.
6. **Open PR** using the template. Be specific about what real-world experience drove the change.

---

## Style

- Markdown: GitHub-flavored, 80-100 char lines where comfortable
- Voice: direct, concrete, technical. No marketing fluff.
- Examples: real code, not pseudocode (unless explicitly illustrative)
- Lists over walls of prose
- One idea per section

---

## Code (Init Script, Scripts)

If touching `scripts/init-project.sh` or similar:

- `bash -n` must pass
- Test by running on a `/tmp/` throwaway project
- Document the change in CHANGELOG

---

## Lessons & Reference Docs

Per-project lessons go into your own project's `memory/lessons.md`. When you have one worth promoting to Shipkit:

1. Confirm it's UNIVERSAL (would apply to other people's projects, not just yours)
2. Open an issue using the "Lesson captured" template
3. PR adds it to `memory/lessons.md` and updates relevant docs

---

## License

By contributing, you agree your contributions are MIT-licensed under the same license as Shipkit.
