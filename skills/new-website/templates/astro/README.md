# Astro starter overlay (the `new-website` kit)

A complete, opinionated overlay you drop on top of a fresh Astro project: the SEO +
theme spine, the test suite, security headers, the preview-noindex function, and CI.
Copy-and-go for an Astro → GitHub → Cloudflare (a Worker) site. The `new-website` skill
drives assembly; this README is the manual reference.

## What's here

```
package.json  tsconfig.json  astro.config.mjs  playwright.config.ts
orphan-exempt.txt             # the pages left unlinked on purpose, one address per line with its reason after a # (none to start with)
package-lock.json             # the exact dependency versions; commit it, CI uses `npm ci`
.nvmrc                        # Node 26 — the starter needs >=22.24.0 (Cloudflare's build reads it)
.gitattributes                # LF line endings for *.sh and scripts/hooks/*, so the pre-push hook runs on Windows
CROFTWEAVER-LICENSE.md        # the licence of the Croftweaver files in this folder (tests, scripts, hooks); keep it when you hand the source on
src/config.ts                 # single source of truth (URL, name, analytics, EEAT)
src/env.d.ts                  # the type of `Astro.locals.lang`, which Base.astro sets for the components inside a page
src/layouts/Base.astro        # title/OG/Twitter/canonical/JSON-LD/no-FOUC theme spine
src/components/EmailLink.astro # crawler-resistant email link: the address is never plain in the HTML; the tap is counted in the browser by the analytics script; refuses the analytics server mode line
src/lib/obfuscate.ts          # build-time encoding for EmailLink (refuses a non-ASCII address)
src/styles/global.css         # light/dark theme tokens (mirror BRAND.md)
src/styles/tables.css         # the table style (website-design-system, "Tables")
src/pages/index.astro         # minimal home so the suite is green from commit 1
src/pages/privacy.astro       # GDPR privacy draft (fill [BRACKET] slots before launch)
src/pages/legal-notice.astro  # English Legal Notice (§ 5 DDG draft; fill [BRACKET] slots before launch)
src/pages/_impressum.astro    # German Impressum, unrouted: swapped in per its header, for owners based in Germany
src/pages/_datenschutz.astro  # German privacy page, unrouted: swapped in per its header, for German-only sites
src/pages/404.astro           # branded 404 page, noindex
public/{robots.txt,llms.txt,_headers,manifest.webmanifest}
public/images/og/default.jpg  # the default 1200×630 share card (`npm run og` makes one per page)
wrangler.jsonc                # the site's Cloudflare Worker: static files from dist/, no script, no workers.dev address (set "name" first)
.github/workflows/ci.yml      # astro check + the suite on push/PR
.github/dependabot.yml        # monthly grouped npm + Actions version updates (delete it if nobody will merge them)
scripts/check_external_links.sh  # warn-only outgoing-link liveness sweep (network; not in CI)
scripts/check_internal_links.sh  # warn-only internal-link audit: orphan / thin / deep pages (offline; not in CI)
scripts/generate_og_cards.py     # branded 1200×630 OG share cards, one per page (npm run og)
scripts/run_og.mjs               # cross-platform launcher for the generator (forwards --check)
scripts/anchor-ids.mjs           # post-build: stable slug id on every h2/h3 (runs in `npm run build`)
scripts/build-marker.mjs         # post-build: the commit SHA into dist/build.txt, so `npm run ship` can check the live site has it; in test builds also dist/test-build-id.txt
scripts/set_pdf_title.py         # sets a hosted PDF's title (Info dict and XMP), the fix when the SEO test flags one (needs pypdf)
scripts/deploy.sh                # `npm run deploy:preview` / `deploy:live`: build and deploy the Worker from this folder, no GitHub connection
scripts/ship.sh                  # `npm run ship`: two-stage sites only, promotes `main` (preview) to `production` (live)
scripts/hooks/pre-push           # blocks a push when the site's checks fail
scripts/wire-hooks.mjs           # run by "prepare" on every `npm install`, which fails without it: wires the pre-push hook
scripts/verify.mjs               # `npm run verify`: CI's install, check, build and test in one command; the pre-push hook runs it
scripts/orphan-exempt.mjs        # reads orphan-exempt.txt for tests/orphans.spec.ts and scripts/check_internal_links.sh
scripts/page-links.mjs           # reads the links of the built pages for the two link reports
scripts/make-icons.mjs           # setup runs it once (`--setup`): draws the site's first letter into the seven icon files, recorded in scripts/icons-made.json
tests/_helpers.ts  tests/_browser-ready.ts  tests/{a11y,seo,navigation,anchors,orphans,images,icons,phone-images,tone,positioning,placeholders,privacy-host,email,links,llms-coverage,tables,served-build,workers-config,language-versions}.spec.ts
tests/fixtures/               # captures of real tool output that a check reads (workers-builds-2026-11-08.txt, axe-core-4.14.0-playwright-4.14.0-incomplete.json)
tests/check_ship_push.sh      # offline gate: ship.sh's publish-failure diagnosis, and its ship.fromGitHub mode on throwaway local repos (pre-push hook + CI)
tests/check_analytics_gate.sh # counter self-test, CSP check, builds as Pages and as Workers Builds would: off in all with USE_ANALYTICS = false (as shipped), or on only when the branch being built (CF_PAGES_BRANCH, else Workers Builds' WORKERS_CI_BRANCH) is PROD_BRANCH; it skips a site still in analytics server mode (the suite's own CI)
tests/check_deploy.sh         # drives `npm run deploy:live` and `deploy:preview` with --dry-run in a throwaway copy with its own git: the tag, build.txt, the printed Wrangler command, the build's environment and each refusal (the suite's own CI)
```
Sibling files in the parent `templates/`: `.gitignore`, `SETUP.md`,
`claude/settings.json` (permission allowlist), `content-guide.md`, `brand.md`.

## Bootstrap a new project

1. **Git first** (see SETUP.md): `mkdir <site> && cd <site> && git init`, copy the
   `templates/.gitignore`, commit.
2. `npm create --yes astro@latest . -- --template minimal --no-install --no-git --yes --skip-houston`
   (Empty, TypeScript **Strict**, and no questions from npm or create-astro; checked with
   npm 11.20.0 and create-astro 5.3.1), then copy `templates/.gitignore` in again: the scaffold
   replaces step 1's `.gitignore` with its own. Requires **Node ≥22.24.0**
   (this starter's floor, never below Astro's own); keep Node current: SETUP.md lists the fixed version of
   each line. The committed `.nvmrc` pins 26 for local + Cloudflare builds.
3. Copy this overlay over the scaffold (the files above, `package.json` included: it carries `engines`,
   which makes npm warn when Node is older than the fixed version of its line) + `tests/`, but not this
   `README.md` (the site's own holds the owner's answers), then:
   ```bash
   npm install
   npx playwright install chromium
   ```
   **Commit the
   `package-lock.json`** — CI uses `npm ci`, which fails without it.
   On **npm ≥11.16**, `install` prints "packages have install scripts not yet covered"
   for scripts it hasn't been told to trust — per npm's own docs this is currently
   advisory only (the scripts still run; a future npm release will start blocking them).
   This `package.json` already decides the three packages that have an install script:
   `fsevents` (macOS only) is approved; `esbuild` and `workerd` (both pulled in by Wrangler)
   are denied, and Wrangler's deploy works without their scripts. If a later
   update brings a package with an install script, the warning names it: approve it with
   `npm approve-scripts <name>`.
4. Set the real domain in `astro.config.mjs` (`site:`), `src/config.ts`
   (`SITE.url`, name, theme color), `public/robots.txt` (the `Sitemap:` line) and
   `public/llms.txt` (every `https://example.com` link). Analytics ships off (`USE_ANALYTICS = false`). For
   Plausible, switch it on as the analytics comment in that file says: `USE_ANALYTICS = true`,
   `scriptHost` and the per-site `scriptId` from the site's installation page in Plausible
   (`<scriptHost>/<your domain>/installation`), the
   same host in `script-src` and `connect-src` of `public/_headers`, and a `PROD_BRANCH`
   that matches the branch Cloudflare builds as the production one, or analytics never
   loads. No analytics: leave it off and delete the privacy page's analytics paragraphs.
   Run `node scripts/make-icons.mjs --setup`: it draws the site's first letter on its `--brand` colour
   (`src/styles/global.css`) into the seven icon files the starter links, and the first `npm test` fails
   without them (a name that starts with no letter A–Z or digit needs `--letter X`). Edit the placeholder
   `manifest.webmanifest`. Set the BRAND
   block in `scripts/generate_og_cards.py` and run `npm run og` to regenerate the
   1200×630 share cards (`public/images/og/`; the starter ships a default).
   Fill the `[BRACKET]` slots in `src/pages/privacy.astro`
   (controller, date, analytics wording — see the comment block in that file).
   In Plausible's installer, untick the optional measurements (outbound links,
   file downloads, form submissions), or keep the page's sentence for each one you leave ticked.
   For a ticked one, click such a link on the live site once and look for its address in the
   instance's report: the sentence says the address is sent and stored.
   Before launch, add the enquiry goal on the site's goals page in Plausible,
   `<scriptHost>/<your domain>/settings/goals` (Settings > Goals; open that address directly,
   owners find the page hard to reach from the dashboard): Add goal, type
   "Custom event", name `Email Tap` (exactly); the form asks for an Event name and a Display name (seen on a self-hosted instance). A click on an email address
   or the contact form's button sends that event; Plausible's documentation says it shows
   only once the goal exists, and earlier ones are not counted. Once a test tap has
   reached Plausible, the goals page offers `Email Tap` to add in one click (seen on a
   self-hosted instance). To see a test tap, choose
   Today or Realtime: Plausible's "Last 7, 28, 30 and 91 days" views end yesterday
   (checked on self-hosted version 3.2.1; the cloud version may differ). On a site just added
   to Plausible, tap again a few minutes later if the
   first tap does not show.
   Analytics server mode (a Pages Function sending each page view) left the starter in 0.35:
   a Worker runs no Pages Functions. A site still in it keeps its own 0.34 files, and
   `EmailLink.astro` here stops the build when `src/config.ts` sets `mode: 'server'`: delete
   that line. The script counts the email tap in the browser.
   Each target you fill here (privacy page, manifest) then comes out of
   `UNFILLED_UNTIL_LAUNCH` in `tests/placeholders.spec.ts`; the test is red until it does.
   The privacy page and the imprint also carry a draft notice, which counts as a
   leftover and leaves only as `AGENTS.md` §5 says, before the entry comes out.
5. `npm run verify` (`npm run check`, then the tests, which build once) — the overlay passes strict TS +
   the whole suite (`tests/*.spec.ts`) out of the box. Then build pages
   test-first (`<Base title="…" description="…">`).

> `links.spec.ts` is the **offline** guard: it only blocks domains you've already
> retired (its `STALE_DOMAINS` list, empty at start) from creeping back in — it makes
> no network calls, so it stays in CI. The **liveness** sweep of the links you keep
> (are they still 200? did one rebrand?) is network-dependent and lives in
> `scripts/check_external_links.sh` + the `outgoing-link-audit` skill — run monthly /
> pre-launch, never in CI.

> `orphans.spec.ts` is the **internal**-link counterpart: it fails if any page in
> `PAGES` is unreachable from the home page by following internal links (a page in the
> sitemap that nothing links to). It's offline and in CI. The richer report — inbound
> link COUNT per page, "thin" pages with a single nav-only link, "deep" pages >3 clicks
> from home, and WHERE to add the missing contextual links per the `site-architecture`
> internal-linking strategy — is `scripts/check_internal_links.sh` + the
> `internal-link-audit` skill. Deliberately-unlinked pages (a paid-ad landing page) go
> in `orphan-exempt.txt` with a reason rather than loosening the test.

> `llms-coverage.spec.ts` keeps `public/llms.txt` (the curated GEO page map) in sync
> both ways: every route in `PAGES` must appear in it as a markdown link to its full
> production URL, and every same-site page link in it must map back to a `PAGES`
> route (no stale entry after a page is removed or renamed). The file is
> hand-maintained, so it drifts silently otherwise. Deliberately-hidden pages (a
> paid-ad landing page — llms.txt is public, listing one would expose it to AI
> engines) go in `LLMS_EXEMPT` with a reason. Whether an entry's *wording* still
> matches the page stays a `website-review` / `website-seo-geo` judgment item.

> `placeholders.spec.ts` reads the **rendered** site for leftovers: each page's copy,
> head metadata, alt texts, aria-labels and JSON-LD, plus the web manifest. It fails on
> an unfilled `[SLOT]` (the `"[MISSING: …]"` content token and the starter's
> `[BRACKET]` slots alike), filler text, an author note (`TODO`), an unrendered
> template expression or a dummy name. The CI grep for `[MISSING:` is the fast
> source-side half; this is the half that reads what a page serves. The starter's
> privacy page, imprint and manifest are listed in its `UNFILLED_UNTIL_LAUNCH`, so
> they are reported on every run instead of failing. That list empties itself (a
> filled page fails until its entry is deleted) and must be empty at launch. The two
> legal pages also carry a draft notice, which counts as a leftover and leaves only as
> `AGENTS.md` §5 says. A
> `"[MISSING: …]"` on a page only warns on your own machine, so a draft branch can be
> pushed, and fails in CI. Not read, so still a human check: the 404 page, `llms.txt`
> (it has slots of its own), and the starter's example values (the name `Example`,
> `hello@example.com`).

## Section anchors

`scripts/anchor-ids.mjs` runs as the second half of `npm run build`: it walks the
built `dist/` HTML and gives every `h2`/`h3` a short slug `id`, so any section is
linkable from an external site with no per-page work. The id is the heading's first
**two meaningful words** (filler words like "the/with/how" dropped), e.g. `<h2>The
outcomes we deliver</h2>` → `id="outcomes-deliver"`; a third word is appended only
to break a clash with another heading on the page, before falling back to a numeric
suffix. A hyphenated name or domain (e.g. `acme-corp`) counts as one word, keeping its
own hyphen. Change the word count via `ID_WORDS` at the top of the script. The ids are written into the **static** HTML (no runtime JS), so crawlers,
AI answer engines and the browser's on-load scroll all see them. `h1` is skipped —
one per page, so its fragment would just duplicate the page URL. `anchors.spec.ts`
proves every internal `#fragment` you write resolves to a real id.

Two kinds of heading are **left alone** (never auto-id'd), so a generated id can
never collide with or fragment a hand-curated one:
- a heading that already has an explicit `id` (`<h2 id="pricing">`) — curated wins;
- a heading inside a `<section>`/`<article>` that has an `id` — that wrapper is
  already the section's anchor (e.g. `<section id="pricing"><h2>…`).

Caveat for links you publish elsewhere: an auto-slug tracks the heading text, so
rewording the heading changes its id and breaks the old link. For any anchor you
hand out externally, **set an explicit `id`** (on the heading or its section) — it
wins over the auto-slug and never drifts.

Deploy: a Cloudflare Worker serving `dist/` as static assets (`wrangler.jsonc`), build
`npm run build`. On a site connected to GitHub (Workers Builds), set the **production branch to
`production`** (must equal `PROD_BRANCH` in `src/config.ts`); `main` stays the preview. A site
deployed by command has no automatic preview: `npm run deploy:preview` gives a Preview link,
`npm run deploy:live` puts the live Worker up, and `PUBLISHING.md`, "Deploy by command", has the
steps. A Worker's Preview links carry `noindex` from Cloudflare; until launch the live
`workers.dev` address is off. Steps for going live: `new-website/references/CLOUDFLARE_FIRST_DEPLOY.md`,
"S" and "A", Launch day (the same guide's "Going live" is for a domain's DNS move). A site made before 0.35 may still be on Pages (`*.pages.dev`, the
`functions/_middleware.ts` noindex and the `CANONICAL_URL` redirect): the same guide's "Sites
already on Pages" has its steps. AI assistant deploying or announcing a
deploy: read `PUBLISHING.md` § "For AI assistants — deploy-time guardrails"
first (preview-vs-live announcements + the cached-404 rule) — every time, not
just the first.

Shared computers: where several people or AI assistants work in one checkout of a
two-stage site, `npm run ship` stops on any unsaved file and on any branch but `main`,
though none of that would be published. `git config ship.fromGitHub true` in that clone
makes it publish GitHub's `main` from a throwaway git worktree instead: nothing in the
folder is built or published, and its unsaved files are only listed. The setting is read
from the clone's own config, never the global one, so a fresh clone keeps the folder check.
`PUBLISHING.md`, "On a shared computer", has the details.
