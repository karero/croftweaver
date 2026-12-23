# DIFF review: Astro 7.5.3, Playwright 1.66.1 and Wrangler 4.177.0 in the starter (2026-12-23)

Branch `deps/starter-042-bumps`, on PR #697's head `b265e1c0`. Artifact: `git diff b265e1c0...HEAD`
without `docs/reviews/` (round 1), then the round's delta (round 2). High depth, as the 0.41 bump
had, since it moves the deploy tool: Codex and GLM 5.3 (melious) every round, fresh-eyes (an Opus
subagent that wrote none of it) in each round. Gate `20261223T105048Z-71599`. Verdict: CLEAN
(no BUG or RISK open; every NIT fixed).

| Round | Reviewer | BUG / RISK / NIT | Tokens (seconds) |
|---|---|---|---|
| 1 | Codex | 0 / 0 / 0 | 78,341 (61) |
| 1 | GLM 5.3 | 0 / 2 / 0 | 72,678 (229) |
| 1 | fresh-eyes | 0 / 0 / 2 | 177,733 (264) |
| 2 | Codex | 0 / 0 / 0 | 65,927 (85) |
| 2 | GLM 5.3 | 0 / 0 / 0 | 61,684 (145) |
| 2 | fresh-eyes | 0 / 0 / 2 | 137,667 (145) |

Total: 594,030 tokens. The plan's own gate (`REVIEW-plan-2026-12-23-deps-042.md`) took 314,783.

## Findings

| Id | Sev | Source | Finding | Status |
|---|---|---|---|---|
| D1 | RISK | GLM | Astro 7.5.3's notes name `@astrojs/vite-plugin-astro` 0.1.7, the lockfile holds 0.1.8 | fixed: 0.1.7 was never published; 7.5.3 asks for `^0.1.8`; its notes are in `deps-042-2026-12-23/vite-plugin-astro-and-vite-changes.txt` |
| D2 | RISK | GLM | "the kit never runs `wrangler init`" rested on a grep of three folders | fixed: the whole-tree grep finds nothing; the plan names it |
| D3 | NIT | fresh-eyes | `wrangler init` in 4.177.0 throws an error carrying the setup steps, not just prints them | fixed in the BUGLOG row and the plan |
| D4 | NIT | fresh-eyes | vite 8.4.2 kept the build on rolldown 1.4.0 beside unused 1.5.1 copies | fixed: `npm update vite --package-lock-only` (8.4.5) leaves one rolldown 1.5.1; suite, `dist/` comparison, audit and canary re-run |
| D5 | NIT | fresh-eyes | "three names … change their set" is true only of names now at more than one version | fixed: wording in the plan and `lockfile-changes.txt` |
| D6 | NIT | fresh-eyes | two nested 1.5.1 copies, not one, and the plugin's was loaded | fixed: wording in the plan |

GLM's round 2 also listed, outside its scope, a RISK that the Wrangler banner captures were not in
that round's evidence. Refuted: both captures were in round 1's evidence, and both seats checked
them there. D5 and D6 change files under `docs/reviews/` only, which the artifact leaves out, so no
round 3 was owed.
