# What the site's tests already check

The launch check runs the site's tests first and does not check again by eye what they check.
This file is the one place that says which test covers which category, written against the
starter's specs in `new-website/templates/astro/tests/`, by what each test asserts, not by its
name.

## The rule

1. Run, in the site's folder: `npm run build`, then
   `npx playwright test --forbid-only 2>&1 | tee <scratch file>` (the whole suite, whatever the
   `test` script says; a `test.only` left in a spec fails the run, a 🔴 blocker). The starter's Playwright config uses the
   `list` reporter: one line per test, with its title and `✓` (passed), `✘` (failed) or `-`
   (skipped). The starter's `playwright.config.ts` filters nothing. If the site's sets `grep`,
   `grepInvert`, `testIgnore` or `testMatch`, or points `testDir` elsewhere, the suite does not
   run in full: that is a 🔴 blocker, and nothing is left to the tests until the filter is gone.
2. A category below counts as **left to the site's tests on a page** only when the output shows
   that page's test, by the title below, as passed. A page whose test was skipped, filtered out
   (a narrowed test command, a `grep` in the config), failed or is missing is the check's, for
   that category, on that page. A filtered-out test leaves no line and no count, so check by
   name: for each page in `PAGES`, put the page in place of `<page>` in the title below and look
   for a line with exactly that title (`seo — head contract on /` is not the line for `/privacy`). Also
   check that every `tests/*.spec.ts` file shows at least one line: a spec with none was
   filtered out by the config, which is a 🟡 finding, and a 🔴 blocker when it is
   `placeholders.spec.ts`, whose warnings the check needs.
3. The tests read only the pages in `PAGES` (`tests/_helpers.ts`). List every built page
   (`dist/**/*.html`; the starter builds each page as a file, so `dist/about.html` is `/about`,
   `dist/a/b.html` is `/a/b` and `dist/index.html` is `/`) that `PAGES` lacks, and
   check those pages yourself. `seo.spec.ts`'s sitemap test already fails for a sitemap page
   missing from `PAGES`, so these are mostly noindex pages and the 404 page.
4. The site's tests are its contract **as they stand in this site**, edits included (a German
   site edits `seo.spec.ts` at the scaffold). An older or edited test may assert less than the
   starter's; the report says so in those words, and does not compare versions.
5. If the site has no such spec file at all, the check does the category and says why.

## The mapping

| Category | Spec | Test title (one per page in `PAGES`) | What it asserts |
|---|---|---|---|
| Images: alt text present, width and height set, modern formats | `images.spec.ts` | `images — <page> uses optimised, dimensioned, described images` | every `<img>` has an `alt` attribute (an empty one is allowed, for a decorative image), `width` and `height`, a `loading` choice and no stretched ratio, and no JPEG/PNG/GIF is served where WebP/AVIF is expected. Not whether the alt text describes the image: that stays a read by eye |
| No page is hidden from search by mistake | `seo.spec.ts` | `seo — <page> is not hidden from search` | no `robots` or `googlebot` meta tag has `noindex` or `none` as a whole rule. Pages in `PAGES` only, meta tags only (the live headers are read in `SKILL.md` §8); a page listed in `HIDDEN_ON_PURPOSE` has no line |
| Exactly one H1 | `seo.spec.ts` | `seo — head contract on <page>` | `h1` count is 1 |
| Title and description length | `seo.spec.ts` | `seo — head contract on <page>` | title not empty and at most 60 characters; description 120 to 160 characters |
| The placeholder warnings the check reads | `placeholders.spec.ts` | `placeholders — no leftover on <page>` | each page's leftovers: a failure, or a `⚠ placeholders:` warning (see "Warnings in the output"). A page whose line is missing has unread warnings: a 🔴 blocker, and the check reads that page for leftovers itself |
| A legal page carries its draft notice or an owner's recorded answer | `placeholders.spec.ts` | `placeholders — <page> keeps its draft notice until the owner's answer is recorded` | one per legal page in `PAGES` only (a page whose last path segment is `privacy`, `datenschutz`, `legal-notice` or `impressum`), not one per page: a legal page passes when the `README.md` has a `legal pages:` answer line, or when it is still listed in `UNFILLED_UNTIL_LAUNCH` and its draft notice is on the page and counted visible by Playwright; otherwise it fails. It does not check that the recorded answer is true, or that the notice is readable (a notice made transparent or placed off-screen still counts) |

Not covered by any test, so always the check's: titles or descriptions shared by two pages,
whether a title or description says what the page is, the starter's example values (the name
`Example`, `hello@example.com`), `public/llms.txt`'s own `[bracket]` slots, the 404 page's
text, and everything under "What the launch check checks" in `SKILL.md`.

## Warnings in the output

The suite passes with some warnings. Read every line that starts with `⚠`:

- `⚠ placeholders:` is a **blocker**, whichever kind: a page still listed in
  `UNFILLED_UNTIL_LAUNCH` ("… is not ready to launch"), or a `[MISSING: …]` content placeholder
  (only a warning outside CI). Quote the line in the report.
- `⚠ positioning coverage:` is a 🟡 finding: a page has no positioning entry.
- A skipped test (`-` in the list, or the summary's "skipped" count) is a 🟡 finding, and its
  page's categories above are the check's.

## Keeping this file right

When a spec in `new-website/templates/astro/tests/` changes what it asserts, or a test's
title, change this table in the same pull request.
