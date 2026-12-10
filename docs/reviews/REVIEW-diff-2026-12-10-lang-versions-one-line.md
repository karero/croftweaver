# DIFF review: the language versions spec prints one line for a page that leaves itself out (2026-12-10)

Base `98f8bb45` (origin/main); round 1 head `7bb5f089`, round 2 head `08bd1132`, final `e2715e9b`. Normal depth, Codex alone (`--seat codex`, REVIEW-RULES) plus the host's fresh-eyes pass at round 1 (a Sonnet subagent that did not write the change), logged. The change is template test code that is copied into users' sites (or, for the page-links fix, a skill script), so the gate is Normal, not Light. The script's warning that the standard pair was not met applies. The brief of every round carried the author's test records, with the fix and without it (`--evidence`).

| Round | Reviewer | BUG / RISK / NIT | What came back |
|---|---|---|---|
| 1 | Codex | 0 / 0 / 0 | No findings; it ran all 512 combinations of three pages' lists and the pass/fail result was unchanged |
| 1 | fresh-eyes | 0 / 1 / 2 | a missing CI case for an empty list; one weak assertion; a header wording |
| 2 | Codex | 0 / 1 / 0 | the empty-list case still passed if the guard lost `theirs.size`: expect the whole fragment |

Tokens and time: Codex 39,047 (74 s), 31,406 (66 s). Fresh-eyes 69,500 (59 s).

## Findings

| Id | Sev | Source | Finding | Status |
|---|---|---|---|---|
| F1-01 | RISK | fresh-eyes | no CI case for a page that lists no version | fixed: case "a version that lists nothing, which the others list" |
| F1-02 | NIT | fresh-eyes | the new case asserts one absent wording only | refuted: the old code's other two lines both contain the asserted text; evidence.md shows the three lines |
| F1-03 | NIT | fresh-eyes | the spec header's parenthetical is muddled | not changed: outside this fix |
| N2-01 | RISK | Codex | the empty-list case still passed with the guard weakened to `!(u === m)` | fixed: the case expects the whole fragment; with the guard weakened the case fails (evidence3.md) |

Codex also listed, each round, claims it could not check from the diff or the records (installed Astro, Playwright and Chromium; the author's earlier runs). The author ran each of them; the records are in the review's `--evidence` files, not committed.

## Tests

- CI step "The language versions spec fires on each rule", reduced to the two new cases and run in a built copy of the starter: with the fix both pass; with origin/main's spec the first fails with the three-line error; with the guard weakened the second fails.
- `make check` on the final head: see the PR.
