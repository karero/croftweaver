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

1. `scripts/deploy.sh` runs Wrangler with `WRANGLER_HIDE_BANNER=true`; its header says why, what
   else the variable hides, and to re-read that when Wrangler's pinned version moves.
   `tests/check_deploy.sh` removes the caller's own `WRANGLER_HIDE_BANNER` in `run()`, and runs
   `deploy:live` and `deploy:preview` against its stand-in wrangler, which prints the variable's
   value; each must print `true`.
2. `docs/UPGRADING.md` names the new floor, `"astro": "^7.5.1"`.
3. `skills/website-motion/SKILL.md`'s Playwright note names 1.66.0, the version the lockfile now
   resolves.

A "Next release notes" row in `docs/BUGLOG.md` asks the notes to mention the new versions and the
hidden banner, and names the paths that still show it.

## Why

- Keeps new sites on current Astro and Wrangler; the maintainer chose to take it before release 0.41.
- Wrangler 4.173.0 added a warning that recommends Cloudflare's `cf` CLI, and 4.173.1's release
  note says it is now shown "on each invocation in coding-agent sessions"
  (`wrangler-4.171-to-4.173.1-changes.txt`). The captures show it for `wrangler deploy --dry-run`
  and for `wrangler preview` with `CLAUDECODE=1`, and not without it: a yellow `WARNING` with an
  `npm install -g cf@latest` line, which says each option needs the user's approval. The kit's
  deploy commands run Wrangler inside the owner's AI session, so every deploy would put that
  suggestion, for a CLI the kit does not use, in front of a non-technical owner's agent.
- `WRANGLER_HIDE_BANNER=true` removes it in both captures. Read in 4.173.1's
  `wrangler-dist/cli.js` (`printWranglerBanner` and the command runner), the variable also hides:
  the version line and its "update available" note, the active-profile line, Wrangler's own
  "requires at least Node.js 22.19.0" warning, and a command's status and deprecation messages
  (`wrangler preview`'s "open beta" note shows in the capture without the variable and not with it).
  None of these is needed here: the starter's Node floor is above 22.19.0, neither `deploy` nor
  `preview` is deprecated in 4.173.1, and a moved pin comes through review, where the header asks
  for a re-read. Errors still show (the capture's login error does).
- No narrower switch: in `cli.js`, `detectAgent()` also looks at the process's ancestry, so
  clearing agent variables for the call would not reliably stop the warning.

## Why not a plain bump

REVIEW-RULES' plain-bump rule does not apply: Wrangler handles logins, and the lockfile adds
packages. So this gets the PLAN gate (Codex and GLM 5.3), then the DIFF gate, as karero/croftweaver#536 did.

## Evidence (this folder)

- `lockfile-changes.txt`: four new package names, `@cloudflare/workers-types` and `@types/ws`
  (dev, from wrangler and miniflare), `esrap` (from Astro's compiler 0.6) and
  `napi-windows-process-start-time` (optional, Windows only, from Vite). Every resolved URL is on
  registry.npmjs.org and has an integrity hash.
- `registry-facts.txt`: the three Node minimums; `esrap` is published by the Svelte team's accounts
  since 2023; `napi-windows-process-start-time` has one maintainer and was first published
  2026-11-13.
- `astro-7.4.13-to-7.5.1-changes.txt` (one line per entry, cut at 210 characters): fixes and opt-in
  features. None removes or renames an option the starter's `astro.config.mjs` sets. Two change
  output a site could see: HTML escaping of non-string values (an object that stringifies to text
  is now escaped) and sitemap 3.7.8 adding i18n fallback pages of dynamic routes.
- Byte comparisons, run locally on Node 26.15.0:
  - The starter's `npm run build` output under origin/main and under this commit: identical except
    `build.txt`, which names the commit.
  - The same two starters with one Markdown page added (`markdown-check-page.md`: heading, list,
    table, footnote, code block, quote, inline HTML, text with colons): identical except
    `build.txt`. This is the only Markdown page either build has; no kit test builds Markdown.
  - croftweaver.com (karero/croftweaver-site at its origin/main, 110 built files, same starting
    versions) built with its own lockfile, then with astro 7.5.1, sitemap 3.7.8 and wrangler
    4.173.1 installed: all 110 files identical. That install resolved vite 8.4.3, not this
    lockfile's 8.4.2, so it supports the Astro change on a larger site, not this exact tree.
- `npm audit` and `npm audit --omit=dev` on this lockfile: 0 vulnerabilities. `npm ls css-what`:
  8.1.0 only, so the #683 override holds.
- CI on Dependabot's head `0d7343e7`: 67 of 67 checks pass, including the website-motion canary
  (`motion-fixture.test.mjs`, 5 of 5) on Playwright 1.66.0 and the starter's Playwright suite.

## How it is tested

- `bash tests/check_deploy.sh` passes, and fails (run 2026-12-15) when:
  - `deploy.sh`'s variable is removed and the caller's shell exports `WRANGLER_HIDE_BANNER=true`
    (both commands print `banner hidden: no`);
  - the variable is set for `live` only (`preview` prints `banner hidden: no`).
- `make check`, `npm audit`, `npm run build`, and CI on the PR head.

## Not covered

- No real, logged-in `wrangler deploy` or `wrangler preview` with 4.173.1: no session has a
  Cloudflare login. `--dry-run` stops before Wrangler; `check_deploy.sh` uses a stand-in; the
  captures run the real Wrangler only up to its dry-run exit or its login check.
- The comparisons ran on Node 26 only; CI builds the starter on Node 22 and 24.
- Commands that run Wrangler outside `deploy.sh` still show the warning in an AI session:
  `npx wrangler login`, and on a site still on Pages, `npx wrangler pages deploy`
  (`templates/PUBLISHING.md`, `references/CLOUDFLARE_FIRST_DEPLOY.md`), which runs on every upload.
  Left as they are here: Pages is the older path sites are moving off, and the warning itself says
  installing `cf` needs the owner's approval. The BUGLOG row names them for the release notes.

## Rollback

Revert the merge commit. A site that synced in between keeps a `deploy.sh` that sets one more
environment variable for Wrangler; removing that line restores Wrangler's full banner.
