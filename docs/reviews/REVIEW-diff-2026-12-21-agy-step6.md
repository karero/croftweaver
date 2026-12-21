# DIFF review: the Antigravity release test installs the Playwright browser (2026-12-19 to 12-21)

Base `8ecd317e` (origin/main). Normal depth, Codex alone (`--seat codex`, REVIEW-RULES), plus the
host's fresh-eyes pass (a Sonnet subagent that did not write the change). The script's warning that
the standard pair was not met applies. Not shipped to sites: the handoff zip does not hold the tool.

| Round | Reviewer | BUG / RISK / NIT | What came back |
|---|---|---|---|
| 1 | Codex | 0 / 1 / 0 | no checked support that the npx install gives `npm test` its browser |
| 1 | fresh-eyes | 0 / 0 / 5 | a stale comment, the not-run report line, two untested lines, the test's npx stub, the manual checklist |

Gate `20261219T154342Z-98615`. No round 2: round 1 had no BUG and no RISK that called for a change.
Tokens: Codex 33,827 (70 s), fresh-eyes 96,146 (32 s).

## Findings

| Id | Sev | Source | Finding | Status |
|---|---|---|---|---|
| F1-01 | RISK | Codex | the stub cannot show that the real install provides the browser | refuted: the BUGLOG row records the same command run by hand in the kept 0.41 site, after which `npm test` passed (106 passed, 2 skipped). The row's account was not re-run here |
| F1-02 | NIT | fresh-eyes | the `NPM_DEADLINE` comment left out the browser install | fixed |
| F1-03 | NIT | fresh-eyes | the not-run report line said the install was run | fixed |
| F1-04 | NIT | fresh-eyes | no test for the "timed out" and "not run" texts | fixed: two tests of `npm_runs` |
| F1-05 | NIT | fresh-eyes | a test that builds its own environment would reach the real npx | not changed: no such test exists |
| F1-06 | NIT | fresh-eyes | `docs/ANTIGRAVITY-TEST.md` step 6 had no browser install | fixed |

The fixes after round 1 were not re-reviewed by a second seat.

## Tests

- `make test-agy-release`: 92 tests, OK.
- With the browser step removed from `npm_runs`, the two whole-tool tests of the install fail. With the
  "timed out" and "not run" texts changed, the two `npm_runs` tests fail.
- `make check` on the head before this trail: see the PR.
