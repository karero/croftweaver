# DIFF review: check_page_text reads the FAQ under German headings (2026-12-14)

Base `04247b01` (origin/main). Normal depth: the change edits a script that ships to users, so it
is never Light. Codex alone (`--seat codex`, REVIEW-RULES) plus the host's fresh-eyes pass at
round 1 (a Sonnet subagent that did not write the change), logged. The script's warning that the
standard pair was not met applies. Gate `20261214T150438Z-17670`.

| Round | Reviewer | BUG / RISK / NIT | What came back |
|---|---|---|---|
| 1 | Codex | 1 / 0 / 0 | The BUGLOG row and a test comment described the old failure wrongly |
| 1 | fresh-eyes | 0 / 1 / 2 | Exact heading match misses variants; a dense BUGLOG row; a negative test that cannot fail against the old code |
| 2 | Codex | 0 / 0 / 0 | Checked each fix and the deferral; no findings |

Tokens and time: Codex 42,301 (146 s) and 87,899 (155 s). Fresh-eyes 80,347 (25 s).

## Findings

| Id | Sev | Source | Finding | Status |
|---|---|---|---|---|
| F1 | BUG | Codex | The BUGLOG row and the test comment said German headings left the schema unchecked; the old code failed a matching page and passed one missing the schema | fixed in `66fa6aa5`; Codex reproduced both before and after |
| F2 | RISK | fresh-eyes | The heading must match exactly, so "Häufig gestellte Fragen (FAQ)" opens no FAQ section | re-sorted: rare (the page-document template names the accepted headings); open BUGLOG row with a fix |
| F3 | NIT | fresh-eyes | The BUGLOG fix row was dense | fixed in `4c097853` |
| F4 | NIT | fresh-eyes | The negative test cannot fail against the old code | not changed: it guards against a later loosening, which Codex confirmed by loosening the match |

Codex listed one UNVERIFIABLE item: the BUGLOG row's "found on a real German page document" and
"rare". The behaviour checked above does not depend on them.

## Why

A German page document's FAQ was never read, so the check failed German pages whose FAQ schema
matched and passed pages that lacked it.
