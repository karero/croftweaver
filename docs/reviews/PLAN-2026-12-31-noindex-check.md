# Plan — refuse a `noindex` left on a page meant for search (kit 0.44)

## Changed after DIFF round 1
`HIDDEN_ON_PURPOSE` is cut, with the three comment rewrites: a hidden page kept in `PAGES` must also be in the sitemap, in `llms.txt` and linked from the site (the drift, llms and orphan tests), so the list asked an owner to advertise the page they were hiding. A hidden page stays out of `PAGES` and the sitemap, as the starter already says. Where the text below names the list, it no longer applies.

## Why
A page given `noindex` by mistake goes live and stays out of search results, and nothing says so. Neither the starter's tests nor the launch check looks. BUGLOG row of 2026-12-31 (`website-launch-check` §8 and `tests/seo.spec.ts`).

## The rule, shared by both checks
From a directive text, lower-cased, first drop each `max-snippet:`, `max-image-preview:`, `max-video-preview:` and `unavailable_after:` together with the value after it (space allowed behind the `:`). Split the rest on commas and white space. The text blocks a page when a word is exactly `noindex` or `none`. So `max-image-preview:none` passes, and `noindex nofollow` fails (a space-separated list is read too, though Google documents commas: erring toward reporting). Only `robots` and `googlebot` are read: what other search engines do is not claimed.

## What
1. **Starter test**, `tests/seo.spec.ts`: a function `blocksIndexing(content)` with its own test of the cases above (as `wholeSiteBlockedFor` has), and a test per page of `PAGES` that reads **every** `meta` element named `robots` or `googlebot`, any case (`$$eval`, not a single locator: `Base.astro` always writes one `robots` tag, so a second makes two). A new `HIDDEN_ON_PURPOSE: string[] = []` lists pages meant to stay out of search; they are skipped, and stay in `PAGES`, so the legal and other page tests still see them. An entry is a route exactly as written in `PAGES`, and a test fails for one that is not there. The failure message names the page and both ways out. Three comments tell owners to take a `noindex` page out of `PAGES` (`Base.astro`, `seo.spec.ts`'s sitemap drift test, `astro.config.mjs`); each is reworded to give both ways: list it in `HIDDEN_ON_PURPOSE` to keep its other tests, or take it out of the sitemap and `PAGES` altogether.
2. **Launch check**, a script `skills/website-launch-check/scripts/check_live_noindex.py <live address>`, run in §8 beside `check_live_analytics.py`; standard library only.
   - Reads `<address>/sitemap-index.xml`, or `/sitemap.xml` when that answers 404; follows one level of `<sitemapindex>`; an index inside an index is "not checked".
   - Fetches each listed address, following redirects. Only a final 2xx answer is judged; anything else (an error status, a timeout) is "not checked" for that address. It judges what it is served: a server that answers 2xx with a bot-check page instead of the page is read as that page.
   - Reads every `X-Robots-Tag` header, and, for an HTML answer, the `robots` and `googlebot` meta tags (Python's `html.parser` module); meta names and crawler names are matched in any case. A header value is taken comma part by comma part, after the value rules are dropped. A part that starts `<name>:`, with or without a space, names a crawler; the name is removed, and that part and the ones after it count only if the name is `googlebot`.
   - Exit 1: at least one page is blocked (each named, with where it was found). Exit 2: nothing blocked, but the sitemap could not be read, listed nothing, or a page was not checked. Exit 0: every listed page was read and none is blocked. Every unread page gets its own "not checked" line, also when the exit is 1.
   - SKILL.md §8 says: exit 1 is 🔴 per page unless the owner says it is meant to be hidden ("owner's choice, <date>"); exit 2, and every "not checked" line under exit 1, is 🟡 "not checked: <reason>", never ✅.
3. **`references/test-coverage.md`**: a row for the new assertion, with its limits (pages in `PAGES`, meta tags only).
4. **BUGLOG**: close the row; add a "Next release notes" line: `whats-new.sh` reports the changed `seo.spec.ts`, and the owner of an existing site merges it by hand; a deliberately hidden page in `PAGES` then goes into `HIDDEN_ON_PURPOSE`.

## Not doing
No change to what `Base.astro` renders. No reading of `robots.txt` (the starter already tests it). No Bing-specific tags.

## How it is tested
- `skills/website-launch-check/scripts/tests/test_check_live_noindex.py` (run by `make test-launch-check`, which CI's `clean.yml` runs; not part of `make check`) starts a local server and runs the script as §8 does: a clean site exits 0; a meta `noindex`, `NONE`, `noindex nofollow`, a second tag, a `googlebot` tag, and each header form (`noindex`, `googlebot: noindex`, `googlebot:noindex`, `GoogleBot: noindex`, a `Robots` tag) exit 1 and name the page; `otherbot: noindex`, `googlebot-news: noindex` and `max-image-preview:none` (tag and header) pass; an index inside an index exits 2, and a run with one blocked and one unread page lists both; a 404 page, no sitemap and an empty sitemap exit 2; a sitemap index is followed.
- Starter, on a copy: the suite passes as it is; a `noindex` on the privacy page, a second `<meta name="ROBOTS" content="None">` and a `googlebot` `noindex` tag each fail **with the new assertion's message**; listing the page in `HIDDEN_ON_PURPOSE` passes.
- One run of the script against a live kit site, output recorded.
- `make check` and `make test-launch-check`.

## Grounding (Google's robots meta page, read with `curl`, 2026-12-31)
`https://developers.google.com/search/docs/crawling-indexing/robots-meta-tag?hl=en`, tags stripped:
- "none Equivalent to noindex, nofollow ."
- "Both the name and the content attributes are case-insensitive. To address a specific crawler, replace the robots value of the name attribute with the user agent token … Google supports two user agent tokens in the robots meta tag; other values are ignored: googlebot : for all text results. googlebot-news : for news results."
- "Any rule that can be used in a robots meta tag can also be specified as an X-Robots-Tag ."
- "you can specify a comma-separated list of rules"
- "The X-Robots-Tag may optionally specify a user agent before the rules. … X-Robots-Tag: googlebot: nofollow X-Robots-Tag: otherbot: noindex, nofollow"
- "Rules specified without a user agent are valid for all crawlers. The HTTP header, the user agent name, and the specified values are not case sensitive."

`googlebot-news` is left out: it keeps a page out of Google News only.

## Status
| Step | State | Evidence |
|---|---|---|
| Plan review | 3 rounds, stopped at 3; the last round's fixes are checked by the DIFF review | gate 20261231T124903Z-38755 |
| Build | not started | |
| DIFF review and PR | not started | |
