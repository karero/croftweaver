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
site: the editor logs in with GitHub at `/keystatic`, edits, saves, and Keystatic commits to
the repository. It costs an adapter, a GitHub App and three secrets, and every editor needs a
GitHub account with write access to the repository (Keystatic's docs). Recommend it only when
local mode is genuinely too technical.

**GitHub mode passes the kit's own checks and ran on Cloudflare on 2026-12-28, on a
single-stage site.** It runs on Workers only: Cloudflare Pages does not run this Worker.

**On the kit's two-stage site** (`main` is the preview, `production` is live), offer it only
under the conditions in "A two-stage site" below.

**Tell the owner before you set it up:**

- **What write access means.** The browser editor needs write access to the whole repository.
  Someone who has it and knows git can reach the live site around any branch prefix or branch
  rule: for example by pushing a branch whose build script deploys (the kit leaves
  Cloudflare's builds of other branches on, and a build holds a token that may deploy; read,
  not tried), or by changing what the owner's `npm run ship` runs. That is true of every
  collaborator today. So give this only to someone you would trust with the live site itself.
- **The admin pages have one of the site's protections.** `public/_headers` does not apply to
  `/keystatic`. `githubMode` adds the rule against framing there. The rest of the site's
  Content-Security-Policy is missing, because the admin does not open with it, and so are the
  three smaller headers (`X-Content-Type-Options`, `Referrer-Policy`, `Permissions-Policy`).
- **Where `main` is protected, or about to be** (`website-team-setup` §5-A), a save waits on
  a new branch until a pull request merges it. A "New branch..." window opens with `edit/`
  filled in; the person types a name after it and clicks "Create branch and save". Someone
  then has to open the pull request and merge it; the owner can ask the assistant. In the
  test, `main` and the live site did not change until then. Only saving was tried with `main`
  protected: if the editor shows an error and offers no branch, as a refused delete did in
  the test on a `production` branch that a GitHub rule closed, the person tells the
  assistant. In the test the `edit/` branch and the preview Cloudflare built from it stayed
  after the merge, and a login on that preview answered 500. (`website-team-setup` §3 has
  GitHub delete merged branches; whether the preview goes with the branch was not tried.)
  After the merge, delete the branch if GitHub did not.
  Recommend the protection. The other choice, no protection on `main`, takes every save on
  `main` unreviewed: live on a single-stage site, to the preview on a two-stage one. The owner
  decides.
  The protection is no review by a second person: it asks for no approval, so an editor can
  merge their own pull request. Where GitHub offers no such rule, `website-team-setup` §5-B
  is only a git hook on each computer, and a browser save does not pass it.

### A two-stage site

Step 3's branch prefix keeps `production` out of the editor's branch list, and that is all it
does: opened by its address, `https://<site>/keystatic/branch/production` still opens, and a
save there goes to `production`. Offer GitHub mode here only when all of the following holds.
Tell the owner points 2 to 4 before you set anything up, then do point 1 before any editor
gets access. The write-access warning above still applies: the rule prevents accidents, it
does not stop someone who means harm.

1. **Two rules on GitHub come first**, both in `website-team-setup` §3b: the table's rule
   against deleting and force-pushing `production`, and `production: owner only` ("Restrict
   updates on `production`"), which lets only repository admins update it. GitHub lists
   deleting as a rule of its own ("Restrict deletions"), so do not count on the second to
   stop one. Set both and read them back. Then run the setup steps further down. Step 6 has
   one `npm run ship` in it, which must publish something and pass: for the owner, git prints
   "Bypassed rule violations", the admin's exception working. Only after step 7 does an
   editor get access.
   **Do not offer it** where GitHub has no such rule (a private repository on the free plan),
   or where someone who is not a repository admin is to run `npm run ship`.
2. **The owner does not edit `production` in the admin**, nor does any other repository admin.
   They are on the rule's exception list, so their save and delete there go through: live with
   no preview, and the next `npm run ship` stops until `production` is merged back into
   `main`. The owner saves to `main` or an `edit/` branch like everyone else.
3. **Say what was not tested:** a second person's account has not been seen refused. In the
   test of 2026-12-28 only a rule with no exceptions refused anything, and it refused the
   owner's own account. That an editor with write access is refused rests on GitHub's
   documentation.
4. **Say what an editor meets.** A save on `main`, or a merged `edit/` branch, is for the
   preview; it goes live when the owner runs `git pull`, then `npm run ship`. (In the test,
   `main` no longer changed the live site once the site had two stages; a save on `main` from
   the admin was not tried there on its own.) Where the rule refuses someone on `production`,
   a save opens the "New branch..." window, and a delete only shows a red bar ("Repository
   rule violations found" and "Cannot update this protected ref.") with no offer of a branch:
   the editor tells the assistant. (Both seen with the exception list empty.)

The editor uses the admin on the live site's address. On a preview address the login answered
500 (on 2026-12-23, and on 2026-12-28 on an `edit/` branch's preview). The likely cause, not
checked: a preview does not get the Worker's secrets.

### Setting it up

A site that already has GitHub mode: if its config already uses `githubMode`, copy the new
`scripts/keystatic-github.mjs` over the old one (step 2's `cp`), build, publish, and run step
7's `curl`. If it does not, run step 5's `git check-ignore` line, do steps 1 to 3 again and
take the kit's new `tests/check_analytics_gate.sh`. The next build puts the site back in
`dist/`.

The steps ran on Cloudflare on 2026-12-28 on a site made from the starter, deployed as a
Worker by Workers Builds from `main` as its production branch (single-stage). The same site
was then switched to two stages for the rule above. Versions:
Astro 7.5.3, `@keystatic/astro` 6.0.0, `@keystatic/core` 0.6.10, `@astrojs/cloudflare`
14.4.11, Wrangler 4.177.0. A save on `main` was live about a minute later, and so was a
merged `edit/` branch after its merge. That was one test site, one public repository on a
personal account, and one GitHub account, the owner's: no second editor's login, and no
refusal of one, was tested. The rule against framing ran on Cloudflare on 2026-12-31, on a
throwaway site with made-up secrets: the admin, the login's redirect and logout carried it,
the last two with their cookies, and `/` kept the site's own policy. No GitHub App and no
sign-in was tried there.

1. **Adapter, one exact version:** `npm install --save-exact @astrojs/cloudflare@14.4.11`.
   Not `npx astro add cloudflare`: that installed v15 (released 2026-12-11), which replaces
   Wrangler with Cloudflare's `cf` CLI and builds outside `dist/`, so the kit's post-build
   step failed (`ENOENT: no such file or directory, scandir 'dist'`). The kit deploys with
   Wrangler. If `astro add cloudflare` already ran, it also left `cloudflare.config.ts`, a
   `.cloudflare/types` entry in `tsconfig.json`, and in `package.json` a `cf` dependency and
   a `generate-types` script. An earlier test, on 2026-12-23, kept them all and still built and deployed;
   v14's code does not mention `cloudflare.config.ts`. Whether they break `npm run check` was
   not checked.
2. **The config.** Copy this skill's file into the site. In the command, the name in braces
   stands for the folder this SKILL.md is in: Claude Code fills it in; with another
   assistant, put that folder's path in its place.
   ```bash
   cp "${CLAUDE_SKILL_DIR}/templates/keystatic-github.mjs" scripts/keystatic-github.mjs
   ```
   Then wrap the config in `astro.config.mjs` with it:
   ```js
   import { githubMode } from './scripts/keystatic-github.mjs';

   export default githubMode(defineConfig({
     // …the site's config as it is…
     integrations: [/* existing */ react(), markdoc(), keystatic()],
   }));
   ```
   `keystatic()` now runs in every build: the `isDev` line goes, and so do any `adapter` and
   `session` lines. In every command but `astro dev`, `githubMode` adds the adapter, with
   pages still built in Node (else the live build lost its analytics), no session and no
   image binding, so the Worker needs no KV namespace and no Images binding. It keeps the
   site in `dist/`, where the kit's scripts look, and puts the Worker's code in
   `.wrangler/server/`. Before each build it deletes `.wrangler/server` and
   `.wrangler/deploy`, and it stops a build that would put the Worker's code in `dist/`. A build
   also adds the rule against framing to what the Worker answers for Keystatic's pages
   (`X-Frame-Options: DENY` and `Content-Security-Policy: frame-ancestors 'none'`), and stops
   when Keystatic's two routes are not where they were, as after an update that moved them: then
   do not take that update until the toolkit has a newer file. `astro dev` stays without the
   adapter: step 5 needs plain Node.

   In `.github/dependabot.yml`, add the adapter to `ignore` beside `typescript`, by name
   alone (no `versions`, no `update-types`), so the monthly update does not move it:
   ```yaml
         - dependency-name: "@astrojs/cloudflare"
   ```
   A newer version comes with a toolkit release that tested it. A **security** pull request
   for this package may still come: before merging it, run
   `bash tests/check_analytics_gate.sh` with the new version. That check can find a lost
   analytics tag only while the site has analytics on. It also clears the built Worker, so
   run `npm run build` again before you deploy by hand.
3. **`keystatic.config.ts`**, on every GitHub-mode site:
   ```ts
   storage: { kind: 'github', repo: 'owner/name', branchPrefix: 'edit/' },
   ```
   The editor's branch list then offers the default branch and branches that start with
   `edit/`. This is no permission: it only keeps `production` out of the list, and on a
   single-stage site any editor can still publish. A save on an `edit/` branch is not live
   until that branch is merged (on a two-stage site, not until the owner then ships); the
   owner can ask the assistant to merge it. Cloudflare may build such a branch as a preview.

   On a two-stage site (only under "A two-stage site" above),
   first run `gh repo view --json defaultBranchRef --jq .defaultBranchRef.name`. It must
   print `main`, because Keystatic always lists the default branch. On any other answer stop
   and ask the owner.
4. **`wrangler.jsonc`**, in `assets`:
   `"run_worker_first": ["/keystatic", "/keystatic/*", "/api/keystatic/*"]`. Without it the
   starter's `"not_found_handling": "404-page"` makes the asset layer answer every browser
   navigation to those paths with the site's 404 page, and the Worker never runs. A request
   without `Sec-Fetch-Mode: navigate`, such as a plain `curl`, still got 200, so check in a
   browser. The adapter writes `.wrangler/server/wrangler.json` from this file, and
   `npx wrangler deploy` uses that.
5. **The GitHub App**, once, on the helper's computer. First:
   ```bash
   git check-ignore -q .env && git check-ignore -q .wrangler/server
   ```
   Stop unless it exits 0: `.env` gets the secrets, and a build copies them into
   `.wrangler/server/.dev.vars`, so git must ignore both. Then `npm run dev`, open
   `http://127.0.0.1:4321/keystatic/setup`, give the published site's URL, and create the
   app on GitHub. Paste the whole URL into "Deployed App URL": with `@keystatic/astro`
   6.0.0 and `@keystatic/core` 0.6.10, typing in that field crashed the page on every
   keystroke. Keystatic creates the app public, with contents write, metadata read and
   pull requests read. GitHub's install page defaults to all repositories: pick **Only
   select repositories** and the site's repository. Keystatic writes four values to `.env`.

   Then open https://github.com/settings/installations and see that the app has **one**
   repository, before any secret goes to the Worker.
6. **Build variable, deploy, then secrets.** `PUBLIC_KEYSTATIC_GITHUB_APP_SLUG` is read at
   build time: set it as a build variable in Workers Builds. Publish the changes of steps 1
   to 4 the way the site publishes any change (on a two-stage site that ends with
   `npm run ship`, which puts the admin on the live site). After that,
   `KEYSTATIC_GITHUB_CLIENT_ID`, `KEYSTATIC_GITHUB_CLIENT_SECRET` and `KEYSTATIC_SECRET` go
   to the Worker, once each: `npx wrangler secret put <NAME>`. Without them
   `/api/keystatic/github/login` answers 500 ("Missing required config"). The test deployed
   the site with the admin first and set the secrets after, on one stage; a two-stage site
   was not set up from the start.
7. **Check in a browser:** open `https://<site>/keystatic`, log in with GitHub, edit an entry
   and save. The commit goes to the branch the editor saves to, by default the repository's
   default branch (Keystatic opens it after login; `main` in the test), and Workers Builds
   deploys it when that is its production branch. Where `main` is protected, the save asks
   for a new `edit/` branch instead: open its pull request, merge it once its checks pass,
   then look at the live site. On a two-stage site a save or a merge reaches only the
   preview: check it there, `git pull`, `npm run ship`, then look at the live site. Tell the
   editor to log out of the admin after editing: its login token is a cookie that scripts on
   any page of the site can read (read in Keystatic's code). Weigh that before adding an
   outside script.

   Then check the rule against framing:
   ```bash
   curl -s -o /dev/null -D - -H 'Sec-Fetch-Mode: navigate' https://<site>/keystatic
   ```
   It must show `200` and the line `content-security-policy: frame-ancestors 'none'`, with
   nothing else on it. Neither `X-Frame-Options` nor the words `frame-ancestors 'none'` alone
   prove anything: the site's own 404 page has both. The extra request header makes `curl` ask
   as a browser does; without it, a site that lacks step 4's `run_worker_first` line answers
   `curl` with the admin and a browser with a 404.

**When an editor leaves**, remove them from the repository's collaborators. That is the step
that counts. If they left in anger, also roll the Worker's build token and secrets.

**Removing GitHub mode**, in this order:

1. Delete the GitHub App. Its secrets are then useless.
2. Remove the editor's write access, if it was only for this.
3. In `astro.config.mjs`, take the `githubMode` wrap and its import out, and delete
   `scripts/keystatic-github.mjs`. `keystatic()` goes back to local mode's dev-only form
   (step 2 of "Local mode") and `storage` to `{ kind: 'local' }`. **`markdoc()` stays while
   any `.mdoc` file exists:** without it the build passes and the pages made from them
   vanish.
4. Take `run_worker_first` out of `wrangler.jsonc`.
5. `npm uninstall @astrojs/cloudflare`, and take its entry out of `.github/dependabot.yml`.
6. `rm -rf .wrangler/server .wrangler/deploy` on **every** computer that has built the site.
   With `githubMode` gone nothing clears these folders, so even `npm run deploy:live` there
   would upload the old Worker.
7. Commit, publish the way the site is published, and check in a browser that
   `https://<the site's address>/keystatic` now shows the site's 404 page.
8. Delete `.env`, then the Worker's secrets and the build variable.
9. Merge or close any open `edit/` branches.

What it does to the kit's own checks:
- Without the protection above, a save on `main` goes live on a single-stage site without
  waiting for CI (on a two-stage one it reaches the preview). CI runs on the commit, but
  Workers Builds does not wait for it: in a test on 2026-12-23, CI on the editor's commit
  failed and ended at 10:16:01Z, and the edit was live by 10:13:49Z. With the protection, the
  test's pull request could not be merged before CI had passed.
- `tests/workers-config.spec.ts` still passes, but it no longer proves that no code runs: the
  adapter's generated config has `main`, and the Worker runs first for the Keystatic paths.
  The header comment of the starter's `wrangler.jsonc` (serves `dist/` with no code of its
  own) is no longer true either.

Not tested: a second editor. A private repository, or one owned by an organization.
Keystatic Cloud in place of your own GitHub App. A site on Cloudflare Pages in place of a
Worker. The CI test installs what npm had published before 2026-12-28, so a newer Wrangler
or Vite plugin, which the adapter brings with it, is not tested.

## Caveats
- Keystatic's default content format is **Markdoc** (`.mdoc`), not plain `.md` — pick
  `fields.markdoc`/`fields.mdx`/`fields.text` to match what the site renders.
- Local-mode admin is dev-only; it is not part of the deployed static site.
- Adds React + Markdoc deps — only worth it when someone actually edits via UI.

## Wiring (done once in the suite)
- `new-website/SKILL.md` §1 Q3 → "if non-technical editor: run `keystatic-setup`"; add
  the skill to `new-website/scripts/copy-skills.sh`'s optional list (only for CMS sites).
- `references/WEBSITE_ARCHITECTURE.md` Part 4 (Keystatic) → point at this skill.

## Verify (scaffold a throwaway CMS site in /tmp)
```
npm install && npm run build      # static prod build succeeds (keystatic gated off in build)
npm run dev                        # open http://localhost:4321/keystatic → admin loads (200)
# create an entry in the UI → a Markdown/Markdoc file appears under src/content/<collection>/
npm test                           # suite stays green
```
