# DIFF review: whats-new names a changed generate_og_cards.py (2026-12-22)

Base `6ce7a7c3` (origin/main). Plan: `PLAN-whats-new-site-owned-changes.md` in this folder (3 rounds
of its own review). Normal depth, Codex alone (`--seat codex`, REVIEW-RULES), plus the host's
fresh-eyes pass in round 1 (a Sonnet subagent that did not write the change). The script's warning
that the standard pair was not met applies.

| Round | Reviewer | BUG / RISK / NIT | What came back |
|---|---|---|---|
| 1 | Codex | 1 / 1 / 0 | O8 wrote the site's copy to the wrong path, so it could not fail; the per-file loop asserted the example diff for every file |
| 1 | fresh-eyes | 0 / 1 / 3 | the same O8 point (as a RISK); a rename is not listed; an unguarded `git log` pipe; a substring `hasnt` |
| 2 | Codex | 0 / 1 / 0 | the example-diff path assumed the list's order is git's |
| 3 | Codex | 0 / 0 / 0 | no findings |

Gate `20261222T082211Z-53379`. Tokens: Codex 33,326 (48 s), 23,135 (43 s), 18,230 (33 s);
fresh-eyes 101,141 (68 s).

## Findings

| Id | Sev | Source | Finding | Status |
|---|---|---|---|---|
| F1-01 | BUG | Codex, fresh-eyes | O8 and the fixture put the site's copy at the site root, not `scripts/`, so no read of the real copy could fail it | fixed; with the script made to read `scripts/generate_og_cards.py`, O8 and two named-file cases fail |
| F1-02 | RISK | Codex | the example-diff line was asserted for every reported file | fixed: one assertion |
| F1-03 | NIT | fresh-eyes | `--diff-filter=M` also skips a renamed file | fixed: the comment says so; checked in a throwaway repo (the old path shows as `D`) |
| F1-04 | NIT | fresh-eyes | `git log \| sed` in the new loop is unguarded under pipefail | refuted: the loop above has the same line, and the same repo just answered `git diff` |
| F1-05 | NIT | fresh-eyes | the O1 "not up to date" check is a substring match | refuted: the same case needs the reported block's exact lines |
| F1-06 | NIT | Codex | plan step 3 overstated the guard | fixed in the plan text |
| F2-01 | RISK | Codex | the expected example path was the list's first entry, not git's | fixed: git's own first path |

Not tested: a failing `git diff` (the guard refuses with an error; no cheap way to make `git diff`
fail after `cat-file` passes).

## Tests

- `bash scripts/test_whats_new.sh`: 233 ok, no FAIL. Against `origin/main`'s `whats-new.sh`, nine
  cases fail (L3, O1 to O6).
- `make check` on the head before this trail: exit 0 (earlier runs failed on a person's name in the
  plan and on a pipe into `sed` under pipefail; both fixed).
