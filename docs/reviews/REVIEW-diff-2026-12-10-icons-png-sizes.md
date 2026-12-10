# DIFF review: the icons spec checks the sizes a rel=icon PNG link declares (2026-12-10)

Base `98f8bb45` (origin/main); round 1 head `48422250`, round 2 head `2d759103`, round 3 head `3a254091` (final). Normal depth, Codex alone (`--seat codex`, REVIEW-RULES) plus the host's fresh-eyes pass at round 1 (a Sonnet subagent that did not write the change), logged. The change is template test code that is copied into users' sites (or, for the page-links fix, a skill script), so the gate is Normal, not Light. The script's warning that the standard pair was not met applies. The brief of every round carried the author's test records, with the fix and without it (`--evidence`).

| Round | Reviewer | BUG / RISK / NIT | What came back |
|---|---|---|---|
| 1 | Codex | 1 / 1 / 0 | a PNG link with no .png and no type was skipped; the query string was dropped before the fetch |
| 1 | fresh-eyes | 0 / 1 / 4 | the same query RISK; no SITE.url guard; no signature check; one bad link ends the test; a stale BUGLOG location |
| 2 | Codex | 1 / 0 / 0 | the CI case for the extensionless link still carried `type="image/png"` |
| 3 | Codex | 0 / 0 / 0 | No findings |

Tokens and time: Codex 41,531 (90 s), 48,849 (58 s), 33,901 (63 s). Fresh-eyes 82,590 (81 s).

## Findings

| Id | Sev | Source | Finding | Status |
|---|---|---|---|---|
| N1-01 | BUG | Codex | a PNG at an extensionless path with no type is skipped, so "every PNG icon link" was wrong | fixed: every same-site `rel~="icon"` link is fetched and read as a PNG by its signature; a CI case links a copy named /icon-bytes with no type |
| N1-02, F1-01 | RISK | Codex, fresh-eyes | the query string is dropped before the fetch | fixed: the request keeps pathname and search |
| F1-02 | NIT | fresh-eyes | no SITE.url guard | fixed: the ICONS tests' own expect |
| F1-03 | NIT | fresh-eyes | no content type or signature check | fixed for the signature; the content type is not checked on purpose |
| F1-04 | NIT | fresh-eyes | the first bad link ends the test | not changed: the neighbouring tests stop at the first failure too |
| F1-05 | NIT | fresh-eyes | the closed BUGLOG row keeps "around line 146" | not changed: the row is closed |
| N2-01 | BUG | Codex | the CI case kept the type attribute, so it would pass if reading by bytes regressed | fixed: the edit drops the type and the step greps the tag; with the test ignoring non-claiming PNGs the step fails on /icon-bytes (evidence3.md) |

Codex also listed, each round, claims it could not check from the diff or the records (installed Astro, Playwright and Chromium; the author's earlier runs). The author ran each of them; the records are in the review's `--evidence` files, not committed.

## Tests

- CI step "The icons spec fails on a PNG icon link with the wrong sizes" run in a built copy of the starter set up as the workflow does: /icon-192.png as 32x32 goes red naming the file and the size; /icon-bytes goes red the same way; 192x192 passes. With origin/main's spec the step fails (no such test). The whole icons spec passes (14 tests).
- `make check` on the final head: see the PR.
