# DIFF review: proof others gave you, and a rule for product pages (2026-12-12)

Base `a87bea30` (origin/main); head `0749b123`. Normal depth, Codex alone (`--seat codex`,
REVIEW-RULES) plus the host's fresh-eyes pass at round 1 (a Sonnet subagent that did not write the
change), logged. The change edits a `SKILL.md` and a review prompt that agents load, so it is never
Light. The script's warning that the standard pair was not met applies. Gate
`20261212T212651Z-80978`.

| Round | Reviewer | BUG / RISK / NIT | What came back |
|---|---|---|---|
| 1 | Codex | 0 / 0 / 0 | No findings; it re-ran the script's extraction of the content prompt and found the whole new sentence in it |
| 1 | fresh-eyes | 0 / 0 / 1 | the new bullet could sit after Authoritativeness |

Tokens and time: Codex 48,180 (35 s). Fresh-eyes 86,685 (27 s).

## Findings

| Id | Sev | Source | Finding | Status |
|---|---|---|---|---|
| F1-01 | NIT | fresh-eyes | "Proof others gave you" overlaps Authoritativeness's "corroborating external mentions"; move it after that bullet | not changed: the bullet's own label says what it asks for, and its place changes nothing an owner does |

Codex listed one UNVERIFIABLE item: no test shows a reviewer model flags a product page that lacks
the new prose. Only a live review of such a page would show it; no finding rests on it.

Round 1 was clean under step 6 (a2), so no further round is owed.

## Why

A magazine interview on how AI picks sources, checked against what the kit already says and
against the studies `ai-seo` cites. Its points on outside mentions and consistent facts were
already covered; these were the two gaps. The owner gave the go to build both in one PR.

## Tests

- Claims sweep: four sentences, all rules for the owner or the reviewer, none a claim of absence.
- `make check` on the reviewed change: exit 0, no failing case. Skipped for this machine: the Perl minimum-version check (CI runs it) and the cases that need `/proc`.
