# DIFF review: check_page_links ends an open li or p the way HTML does (2026-12-10)

Base `98f8bb45` (origin/main); round 1 head `f0bec215`, round 2 head `9f743db9`, final `37d2c5e3`. Normal depth, Codex alone (`--seat codex`, REVIEW-RULES) plus the host's fresh-eyes pass at round 1 (a Sonnet subagent that did not write the change), logged. The change is template test code that is copied into users' sites (or, for the page-links fix, a skill script), so the gate is Normal, not Light. The script's warning that the standard pair was not met applies. The brief of every round carried the author's test records, with the fix and without it (`--evidence`).

| Round | Reviewer | BUG / RISK / NIT | What came back |
|---|---|---|---|
| 1 | Codex | 0 / 1 / 0 | no comparison with a real HTML parser; a hidden formatting element across an implied `</p>` |
| 1 | fresh-eyes | 0 / 1 / 4 | no test reaches the scope guards; `table` and quirks mode; SVG and nested form; quadratic scan; heading rule |
| 2 | Codex | 0 / 1 / 0 | the BUGLOG row's impact claim leaves out the `main` and `nav` markers |

Tokens and time: Codex 30,945 (112 s), 40,653 (94 s). Fresh-eyes 71,712 (180 s).

## Findings

| Id | Sev | Source | Finding | Status |
|---|---|---|---|---|
| N1-01 | RISK | Codex | no check against a real parser; a hidden formatting element is dropped when the `p` ends | re-sorted: rare. A differential run of the scanner and Chromium on 6000 random fragments: 12 differ (origin/main's script differs on 133, and on those 12), all with misnested or stray end tags or a hidden element left open across an implied end, all old behaviour. Logged as a BUGLOG follow-up row |
| F1-01 | RISK | fresh-eyes | no test reaches P_STOPS or LI_STOPS | fixed: a test for a `p` inside a `button` and an `li` in a table cell; with both sets cut down it fails |
| F1-02 | NIT | fresh-eyes | `table` ends a `p` only in standards mode | fixed: the comment says so; the test no longer uses `table` |
| F1-03 | NIT | fresh-eyes | SVG and MathML scope markers and a nested form are not followed | fixed: named in the comment and the follow-up row |
| F1-04 | NIT | fresh-eyes | 5000 unclosed divs take 0.7 s | not changed: no real page is that deep (a judgment; no inventory of built sites was made) |
| F1-05 | NIT | fresh-eyes | a heading start tag does not end an open heading | not changed: old behaviour, outside the row |
| N2-01 | RISK | Codex | the follow-up row says a page needs a `hidden` attribute to be affected; misnested end tags also move the `main` and `nav` markers | fixed: the row says so, with the fragment |

Codex also listed, each round, claims it could not check from the diff or the records (installed Astro, Playwright and Chromium; the author's earlier runs). The author ran each of them; the records are in the review's `--evidence` files, not committed.

## Tests

- `python3 -m unittest discover -s skills/internal-link-audit/scripts/tests`: 48 tests pass; with origin/main's script the 8 new subtests fail; with `LI_STOPS` cut to `{ul, ol}` and `P_STOPS` emptied the new scope test fails (evidence2.md).
- `make check` on the final head: see the PR.
