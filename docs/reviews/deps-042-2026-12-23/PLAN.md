# Plan: Astro 7.5.3, Playwright 1.66.1 and Wrangler 4.177.0 in the starter (release 0.42)

## What

The release check for 0.42 (Step 1b) found three direct dependencies of the starter,
`skills/new-website/templates/astro`, behind the newest release:

| Package | From | To |
|---|---|---|
| astro | ^7.5.1 (locked 7.5.1) | ^7.5.3 (locked 7.5.3) |
| @playwright/test | ^1.66.0 (locked 1.66.0) | ^1.66.1 (locked 1.66.1) |
| wrangler | 4.173.1 (pinned) | 4.177.0 (pinned) |

The lockfile is `npm install --package-lock-only` after the `package.json` change, nothing else.
This branch sits on PR #697's head, `b265e1c0` (`fix/starter-domutils-advisories`, the domutils
fix), so its lockfile keeps that fix's `overrides` block; it is rebased onto `main` once #697 merges.

Plus the edits the bump needs:

1. `scripts/deploy.sh`'s header line moves to "Read in Wrangler 4.177.0," after the re-read below;
   `scripts/check_wrangler_banner.sh` fails until it does.
2. `docs/UPGRADING.md` names the new floor, `"astro": "^7.5.3"`.
3. `skills/website-motion/SKILL.md`'s Playwright note names 1.66.1, the version the lockfile now
   resolves, once its canary has passed on it.

A "Next release notes" row in `docs/BUGLOG.md` asks the notes to name the new versions.

Not changed: TypeScript stays on 6. `@astrojs/check` 0.9.12, the newest, still peers
`typescript ^5.0.0 || ^6.0.0` (`npm view @astrojs/check peerDependencies`, 2026-12-23), so the
`ignore:` entry in both `dependabot.yml` files stays; their `ignore:` rules are the same.

## Why

Keeps new sites on current releases, and the release skill's Step 1b asks for it before 0.42.

## Why not a plain bump

REVIEW-RULES' plain-bump rule does not apply: Wrangler handles the Cloudflare login. So this plan
gets the PLAN gate, then the DIFF gate, as the 0.41 bump did (`../deps-astro-7.5-2026-12-15/`).

## What changes (evidence in this folder)

- `astro-7.5.1-to-7.5.3-changes.txt`, `wrangler-4.173.1-to-4.177.0-changes.txt` (the release
  notes whole). Astro: fixes and two options behind
  `experimental.incrementalBuild`; none removes or renames an option the starter's
  `astro.config.mjs` sets. Wrangler: 4.177.0 drops the `cloudflare` TypeScript SDK from its
  dependencies, and `wrangler init` for a new project now prints setup instructions instead of
  scaffolding one; the kit runs `wrangler init` nowhere (`git grep -n -E "wrangler (init|setup)"`
  over skills, docs and scripts: no match). Playwright 1.66.1 moves Chromium to 161.0.8219.4,
  so a machine downloads that browser build on its next `npx playwright install`.
- `lockfile-changes.txt`: no package name is new; 36 leave: the `cloudflare` SDK and 34 packages
  only it used, and `std-env`, which only `unifont` 1.0.3 used (`unifont` moves to 1.1.0). Some
  names now resolve to two versions: `rolldown` and its bindings, `@oxc-project/types` and
  `@tybys/wasm-util` gain a newer one at a nested path, and `undici` moves to 8.14.1 at the root
  (for `unifont`) while Wrangler, Miniflare and `@cloudflare/workers-utils` keep their pinned
  8.13.1 nested. Every entry resolves on registry.npmjs.org with an integrity hash. Astro 7.5.3
  asks for `rolldown ~1.5.0` while the locked `vite` 8.4.2 asks for `~1.4.0`, so the lockfile holds
  both (1.4.0 at the root, 1.5.1 under `astro` and `@astrojs/vite-plugin-astro`). Moving `vite`
  to 8.4.5 would leave one, but that is a bump of its own.
- `wrangler-4.177.0-cli-excerpts.txt`: `printWranglerBanner` and the command runner's lines that
  read `WRANGLER_HIDE_BANNER` are byte-identical to 4.173.1's; the Node minimum is still 22.19.0;
  `wrangler deploy` is still `stable` and `wrangler preview` still `open beta`. So the header's
  list of what the variable hides stays true.
- `wrangler-4.177.0-deploy-dry-run.txt`: `wrangler deploy --dry-run` in an empty environment with
  `CLAUDECODE=1` prints the banner and the `cf` warning; with `WRANGLER_HIDE_BANNER=true` added it
  prints neither; with neither variable, the banner only.

## How it is tested

- `npm audit --package-lock-only`, with and without `--omit=dev`: 0 vulnerabilities.
- `bash scripts/check_wrangler_banner.sh` and `bash scripts/check_node_floor.sh` pass (Astro 7.5.3
  asks for Node >=22.23.4, inside the starter's `^22.24.0 || ^24.24.0 || >=26.15.0`).
- The starter, installed with `npm ci` in a scratch copy, after CI's icon step: `npm run check`
  0 errors; `npm test` 106 passed, 2 skipped (the blank starter has no language sets and no
  positioning terms).
- The same copy's `dist/` against the domutils branch's, both built by the test run: identical
  except `test-build-id.txt`, which differs on every build.
- The website-motion canary (`motion-fixture.test.mjs`, `MOTION_FIXTURE_REQUIRED=1`) on Playwright 1.66.1: 5 of 5 pass.
- `make check`, and CI on the PR head.

## Not covered

- No real, logged-in `wrangler deploy` or `wrangler preview` with 4.177.0: no session has a
  Cloudflare login. The capture runs the real Wrangler to its dry-run exit.
- The comparisons ran on Node 26 only; CI runs the starter on Node 22 and 24.

## Rollback

Revert the merge commit; the lockfile goes back with it.
