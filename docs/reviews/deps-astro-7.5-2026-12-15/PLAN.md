# Plan: Astro 7.5.1 and Wrangler 4.173.1 in the starter (Dependabot #684)

## What

Take Dependabot's karero/croftweaver#684 (its commit, cherry-picked unchanged) into the starter,
`skills/new-website/templates/astro`:

| Package | From | To |
|---|---|---|
| astro | 7.4.13 | 7.5.1 |
| @astrojs/sitemap | 3.7.6 | 3.7.8 |
| wrangler | 4.171.0 | 4.173.1 (pinned) |
| @playwright/test | 1.65.1 | 1.66.0 |
| @types/node | 26.6.11 | 26.6.12 |

Plus three changes of our own:

1. `scripts/deploy.sh` runs Wrangler with `WRANGLER_HIDE_BANNER=true`, with a header line saying why.
   `tests/check_deploy.sh`'s stand-in wrangler prints whether that variable reached it, and the
   `site-one` live case requires `true`.
2. `docs/UPGRADING.md` names the new floor, `"astro": "^7.5.1"`.
3. `skills/website-motion/SKILL.md`'s Playwright note names 1.66.0, the version the lockfile now
   resolves.

A "Next release notes" row in `docs/BUGLOG.md` asks the notes to mention the new versions and the
hidden banner.

## Why

- Keeps new sites on current Astro and Wrangler; the maintainer chose to take it before release 0.41.
- Wrangler 4.173.0 added a banner that recommends Cloudflare's `cf` CLI; 4.173.1 shows it on every
  run in a coding-agent session (release notes in `wrangler-4.171-to-4.173.1-changes.txt`). The
  capture `wrangler-4.173.1-deploy-dry-run.txt` shows it: a yellow `WARNING` with an
  `npm install -g cf@latest` line. The kit's deploy commands run Wrangler inside the owner's AI
  session, so every deploy would put an install suggestion for a CLI the kit does not use in front
  of a non-technical owner's agent. The same capture shows `WRANGLER_HIDE_BANNER=true` removes it,
  and the variable changes nothing else in that run.

## Why not a plain bump

REVIEW-RULES' plain-bump rule does not apply: Wrangler handles logins, and the lockfile adds
packages. So this gets the PLAN gate (Codex and GLM 5.3), then the DIFF gate, as karero/croftweaver#536 did.

## Evidence (this folder)

- `lockfile-changes.txt`: four new package names: `@cloudflare/workers-types` and `@types/ws`
  (dev, from wrangler and miniflare), `esrap` (Astro's compiler 0.6; a Svelte-team package since
  2023), `napi-windows-process-start-time` (optional, Windows only, from Vite; one maintainer, a
  Vite team member; first published 2026-11-13). Every resolved URL is on registry.npmjs.org and
  has an integrity hash.
- `astro-7.4.13-to-7.5.1-changes.txt`: fixes and opt-in features. None removes or renames an option
  the starter's `astro.config.mjs` sets. Two change output a site could see: HTML escaping of non-string values (an
  object that stringifies to text is now escaped) and sitemap 3.7.8 adding i18n fallback pages of
  dynamic routes. The compiler moves to 0.6 (fixes a crash on older x64 CPUs).
- Byte comparison, run locally on Node 26.15.0:
  - The starter's `npm run build` output under origin/main and under this commit: identical except
    `build.txt`, which names the commit.
  - croftweaver.com (karero/croftweaver-site at its origin/main, 110 built files, same starting
    versions as the starter) built with its own lockfile, then with astro 7.5.1, sitemap 3.7.8 and
    wrangler 4.173.1 installed: all 110 files byte-identical. That install resolved vite 8.4.3,
    not the lockfile's 8.4.2.
- `npm audit` and `npm audit --omit=dev`: 0 vulnerabilities. `npm ls css-what`: 8.1.0 only (the
  #683 override holds).
- Node floor: astro 7.5.1 needs `>=22.23.4`, wrangler 4.173.1 `>=22.19.0`, Playwright 1.66.0 `>=20`;
  the starter asks for `^22.24.0 || ^24.24.0 || >=26.15.0`, so it does not move.
- CI on Dependabot's head `0d7343e7`: 67 of 67 checks pass, including the website-motion canary
  (`motion-fixture.test.mjs`, 5 of 5) on Playwright 1.66.0 and the starter's Playwright suite.

## How it is tested

- `bash tests/check_deploy.sh` in the starter passes, and fails with `deploy.sh`'s new variable
  removed (`site-one: wrangler did not run with WRANGLER_HIDE_BANNER=true`, run 2026-12-15).
- `make check`, `npm audit`, `npm run build`, and CI on the PR head.

## Not covered

- No real, logged-in `wrangler deploy` or `wrangler preview` with 4.173.1: no session has a
  Cloudflare login. The dry runs and CI exercise everything up to the upload.
- The byte comparisons ran on Node 26 only and on two sites without Markdown pages, so the new
  Markdown engine (`@astrojs/markdown-satteri` 0.5.0) is exercised only by the kit's own tests.
- An owner who runs Wrangler by hand (`npx wrangler login`, as PUBLISHING.md says) still sees the
  banner. That is a one-off and the banner itself says installing `cf` needs the user's approval.

## Rollback

Revert the merge commit. A site that synced in between keeps a `deploy.sh` that sets one more
environment variable; it only hides Wrangler's banner.
