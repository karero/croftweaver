# DIFF review: two BUGLOG notes from croftweaver.com's 0.42 sync (2026-12-28)

Gate: Light (prose only: BUGLOG entries), Codex alone at medium effort (REVIEW-RULES). 1 round, 22,606 tokens.

| # | Class | Source | Finding | Disposition |
|---|---|---|---|---|
| 1 | RISK | codex | The smaller lockfile step was recommended as if it moved nothing else; the site's own record says one package still moved | fixed: the row now says to read the lockfile diff, put back what moved, and try the step on a copy of the starter first |
| 2 | unsupported claim | codex | "the printed diagnosis was not kept": the report says only that the cause was not captured | fixed: narrowed to that |

The fixes are wording and were not reviewed again.
