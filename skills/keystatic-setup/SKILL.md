---
name: keystatic-setup
description: >
  Add Keystatic — a git-based CMS from the Keystone team — to a new-website Astro
  scaffold, so a non-technical person can edit content through a UI while the data
  still rests as Markdown in the GitHub repo. Wires LOCAL storage mode (edit in the
  dev server, commit/push); documents the GitHub-mode upgrade for browser
  editing. Run ONCE, at scaffold time, when new-website Q3 = "a non-technical person
  edits content". Trigger phrases: "add a CMS", "Keystatic", "non-technical editor",
  "client edits content", "git-based CMS".
---

# Keystatic setup (scaffold-time, opt-in)

Adds an optional editor UI to the `new-website` Astro overlay. **Opt-in:** the default
scaffold is CMS-free (Markdown-in-git is the workflow). Run this only when new-website
§1 Q3 says a non-technical person edits after launch. Keystatic is git-based — it writes
Markdown/Markdoc into the repo, so "data rests in your GitHub" stays literally true and,
in local mode, the site stays free + static. (Keystatic is built by Thinkmill, the Keystone team.)

Prereq: the site uses **Content Collections** (new-website Q1) — Keystatic edits the
files those collections read. If the site is flat pages only, add a collection first.

## Local mode (what this skill wires up)

Edit via the dev server; Keystatic commits nothing on its own — you review and `git
commit`/`push`, Cloudflare deploys. The admin runs in `astro dev` only; the production
build stays fully static (no adapter, no auth, no server). Steps applied to the project:

1. **Install** (per the official Astro guide — verify current commands at keystatic.com):
   ```bash
   npm install @keystatic/core @keystatic/astro
   npx astro add react markdoc          # admin UI (React) + content format (Markdoc)
   ```
2. **`astro.config.mjs`** — add the integrations. The `keystatic()` integration injects a
   **server-rendered** `/keystatic` admin route, so adding it unconditionally fails the static
   build with `[NoAdapterInstalled]` (verified). For local mode, **gate it to `astro dev`** —
   the admin runs locally, production stays fully static, no adapter needed:
   ```js
   import react from '@astrojs/react';
   import markdoc from '@astrojs/markdoc';
   import keystatic from '@keystatic/astro';

   const isDev = process.argv.includes('dev');   // keystatic admin = dev-only

   export default defineConfig({
     // …existing site/trailingSlash/build…
     integrations: [/* existing */ react(), markdoc(), ...(isDev ? [keystatic()] : [])],
     output: 'static',
   });
   ```
   The `keystatic()` integration **auto-injects** the `/keystatic` admin route + its API —
   you do NOT hand-write route files. (On 2026-12-23, on Astro 7.5.1, the Install step put
   in `@keystatic/core` 0.6.10, `@keystatic/astro` 6.0.0, `@astrojs/react` 7.1.11,
   `@astrojs/markdoc` 2.1.7 and `react` 19.3.1. Let `npx astro add` pick the majors rather
   than pinning from a note; `@astrojs/markdoc@^1` is capped at `astro: ^6.0.0` and will not
   install on an Astro 7 site.)
3. **`keystatic.config.ts`** at the repo root — one collection per repeating content type,
   each `path` pointing into `src/content/`:
   ```ts
   import { config, fields, collection } from '@keystatic/core';
   export default config({
     storage: { kind: 'local' },
     collections: {
       posts: collection({
         label: 'Posts',
         slugField: 'title',
         path: 'src/content/posts/*',
         format: { contentField: 'content' },
         schema: {
           title: fields.slug({ name: { label: 'Title' } }),
           content: fields.markdoc({ label: 'Content' }),
         },
       }),
     },
   });
   ```
   **The `label:` strings ARE the CMS UI the owner sees daily** — write them in the
   owner's language, not English (a German owner gets `label: 'Beiträge'` / `'Titel'` /
   `'Inhalt'`). For a multilingual site built with `astro-i18n-setup`: per-locale
   entry dirs → mirror them as separate collections (one per locale directory — a single
   `path` glob can't span locale subdirectories, and a mis-scoped path leaves the other
   locale uneditable); a `locale` frontmatter field → keep ONE collection and add that
   field to the Keystatic schema.
   Mirror the site's real Content Collections (the same `path`/schema the Astro
   `src/content.config.ts` reads), so the CMS and the site agree on shape.
4. **Allowlist** — `Bash(npx keystatic:*)` + `WebFetch(domain:keystatic.com)` already ship
   in the template `settings.json`; just confirm they're present in the project's copy
   (don't re-add — avoid duplicates).
5. **README** — document the workflow: `npm run dev` → open `/keystatic` → edit → the files
   under `src/content/` change → `git commit && git push` → Cloudflare deploys.

## GitHub mode (browser editing; documented, not wired by default)

Local mode needs the editor to run a dev server. GitHub mode puts the admin on the published
site: the editor logs in with GitHub at `/keystatic`, edits, saves, and Keystatic commits
straight to the repository. It costs an adapter, a GitHub App and three secrets, and every
editor needs a GitHub account with write access to the repository (Keystatic's docs).
Recommend it only when local mode is genuinely too technical.

**Not usable on a kit site as it stands. Tell the owner before offering it:**
- With the adapter, `tests/served-build.spec.ts` fails (see the checks below), so the commit
  that sets GitHub mode up cannot pass the pre-push gate or CI. Do not push past the gate on
  your own; go on only if the owner decides to, knowing CI stays red until the kit is fixed
  (`docs/BUGLOG.md`, the `build-marker.mjs` row).
- Do not offer it on the kit's default two-stage site (`main` is the preview, `production` is
  live). In a test on 2026-12-23 a save on `main`, the default, reached only the preview, but
  the admin's branch picker lists `production` too: a save there went live with no preview, and
  promoting `main` was then refused until someone merges `production` into `main`
  (`docs/BUGLOG.md`, the two-stage row). On the preview address the login answered 500: the
  secrets were set only for production, and setting them for previews was not tried.
- Workers only. Do not set it up on a site on Cloudflare Pages: once `.env` holds the
  secrets (step 5), the build copies them into `dist/server/.dev.vars`, and the kit's Pages
  upload (`npx wrangler pages deploy dist`) could publish that file (not tested). On a Worker
  the assets come from `dist/client`, and the secrets file is outside it.

The steps below were tested on 2026-12-23 on a site made from the starter, deployed as a
Worker by Workers Builds from `main` as its production branch (single-stage). Versions: Astro 7.5.1,
`@keystatic/astro` 6.0.0, `@keystatic/core` 0.6.10, `@astrojs/cloudflare` 14.4.11, Wrangler
4.173.1. An edit saved in the browser was live
within 57 seconds of its commit. These steps worked:

1. **Adapter, the v14 line:** `npm install @astrojs/cloudflare@^14.4.11`. Not `npx astro
   add cloudflare`: that installed v15 (released 2026-12-11), which replaces Wrangler with
   Cloudflare's `cf` CLI and builds outside `dist/`, so the kit's post-build step failed
   (`ENOENT: no such file or directory, scandir 'dist'`). The kit deploys with Wrangler. If
   `astro add cloudflare` already ran, it also left `cloudflare.config.ts`, a
   `.cloudflare/types` entry in `tsconfig.json`, and in `package.json` a `cf` dependency and a
   `generate-types` script. The test kept them all and still built and deployed; v14's code
   does not mention `cloudflare.config.ts`. Whether they break `npm run check` was not
   checked.
2. **`astro.config.mjs`:** `keystatic()` now runs in every build, and the adapter in every
   build but dev:
   ```js
   import cloudflare from '@astrojs/cloudflare';

   const isDev = process.argv.includes('dev');   // dev stays in Node: see below

   export default defineConfig({
     // …existing…
     integrations: [/* existing */ react(), markdoc(), keystatic()],
     adapter: isDev ? undefined : cloudflare({ imageService: 'compile' }),
     session: false,
   });
   ```
   `session: false` and `imageService: 'compile'` keep the Worker free of a KV namespace and
   an Images binding (after deploy its only binding was `ASSETS`). Dev runs without the
   adapter: with it, dev ran in workerd and Keystatic's API failed (`exports is not
   defined`), and Keystatic's Worker build refuses to create the GitHub App ("non-Node.js
   environment"), which step 5 needs.
3. **`keystatic.config.ts`:** `storage: { kind: 'github', repo: 'owner/name' }`.
4. **`wrangler.jsonc`**, in `assets`:
   `"run_worker_first": ["/keystatic", "/keystatic/*", "/api/keystatic/*"]`. Without it the
   starter's `"not_found_handling": "404-page"` makes the asset layer answer every browser
   navigation to those paths with the site's 404 page, and the Worker never runs. A request
   without `Sec-Fetch-Mode: navigate`, such as a plain `curl`, still got 200, so check in a
   browser. The adapter writes `dist/server/wrangler.json` from this file, and `npx wrangler
   deploy` uses that.
5. **The GitHub App**, once, on the helper's computer: `npm run dev`, open
   `http://127.0.0.1:4321/keystatic/setup`, give the published site's URL, and create the
   app on GitHub. Paste the whole URL into "Deployed App URL": with `@keystatic/astro`
   6.0.0 and `@keystatic/core` 0.6.10, typing in that field crashed the page on every
   keystroke. Keystatic creates the app public, with contents write, metadata read and
   pull requests read. GitHub's install page defaults to all repositories: pick **Only
   select repositories** and the site's repository. Keystatic writes four values to `.env`,
   which the starter keeps out of git.
6. **Secrets:** `KEYSTATIC_GITHUB_CLIENT_ID`, `KEYSTATIC_GITHUB_CLIENT_SECRET` and
   `KEYSTATIC_SECRET` go to the Worker, once each: `npx wrangler secret put <NAME>`. Without
   them `/api/keystatic/github/login` answers 500 ("Missing required config").
   `PUBLIC_KEYSTATIC_GITHUB_APP_SLUG` is read at build time: set it as a build variable in
   Workers Builds.
7. **Check in a browser:** open `https://<site>/keystatic`, log in with GitHub, edit an
   entry and save. The commit goes to the branch the editor saves to, by default the
   repository's default branch (Keystatic opens it after login; `main` in the test), and
   Workers Builds deploys it when that is its production branch.

What it does to the kit's own checks:
- A save is a commit that nobody reviewed. CI runs on it, but Workers Builds does not wait
  for CI: in the test, CI on the editor's commit failed and ended at 10:16:01Z, and the edit
  was live by 10:13:49Z.
- With the adapter the site is served from `dist/client`, but `scripts/build-marker.mjs`
  still writes `dist/build.txt` and `dist/test-build-id.txt`. In the test `/build.txt`
  answered 404 and `tests/served-build.spec.ts` failed, so the pre-push hook, which runs the
  tests, would fail as well, and so would `npm run ship` and `npm run deploy:live`, which
  check `/build.txt` (none was run). The same script's refusal of Astro's default icon looks
  only at `dist/favicon.*`, which the adapter leaves empty (the icons are in `dist/client`),
  so a build with Astro's logo is no longer refused. The kit does not handle this yet.
- `tests/workers-config.spec.ts` still passes, but its point (no `main` in `wrangler.jsonc`, so
  no script runs before the static files) no longer holds: the adapter's generated config has
  `main`, and the Worker runs first for the Keystatic paths. Its `./dist` check passes too,
  but the files are served from `dist/client`. The header comment of the starter's
  `wrangler.jsonc` (serves `dist/` with no code of its own) is no longer true either.
- Not checked: the adapter prerenders pages in workerd, and `src/config.ts` reads
  `process.env` to decide whether analytics loads. The test site had analytics off, so
  whether analytics still appears on the live site is unknown.

Not tested: a ruleset that requires pull requests on `main`: GitHub would refuse the direct commit; Keystatic can save
to a branch instead. A second editor. Keystatic Cloud in place of your own GitHub App. A
site on Cloudflare Pages in place of a Worker.

## Caveats
- Keystatic's default content format is **Markdoc** (`.mdoc`), not plain `.md` — pick
  `fields.markdoc`/`fields.mdx`/`fields.text` to match what the site renders.
- Local-mode admin is dev-only; it is not part of the deployed static site.
- Adds React + Markdoc deps — only worth it when someone actually edits via UI.

## Wiring (done once in the suite)
- `new-website/SKILL.md` §1 Q3 → "if non-technical editor: run `keystatic-setup`"; add
  the skill to the §3 bundled-skills copy list (conditional — only for CMS sites).
- `references/WEBSITE_ARCHITECTURE.md` Part 4 (Keystatic) → point at this skill.

## Verify (scaffold a throwaway CMS site in /tmp)
```
npm install && npm run build      # static prod build succeeds (keystatic gated off in build)
npm run dev                        # open http://localhost:4321/keystatic → admin loads (200)
# create an entry in the UI → a Markdown/Markdoc file appears under src/content/<collection>/
npm test                           # suite stays green
```
