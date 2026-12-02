# DIFF review: the Antigravity release test trusts a confirmed removal from UNFILLED_UNTIL_LAUNCH (2026-12-02)

Base `dbdedb36` (origin/main). Depth: Normal (a guard script, so not Light). Seat: Codex alone (REVIEW-RULES; nothing
in the High row). The host's fresh-eyes pass ran at round 1 (a Sonnet subagent that did not write the change) and is
logged. The script's warning that the standard pair was not met applies. Round 1 read the whole diff with the evidence
file (the test records); rounds 2 and 3 read the fixes with `--verify` and the prior findings.

| Round | Reviewer | BUG / RISK / NIT | What came back |
|---|---|---|---|
| 1 (head `e40dc787`) | Codex | 1 / 1 / 0 | a spec that is not UTF-8 crashes the check; Playwright's real output never shown |
| 1 | fresh-eyes | 0 / 2 / 4 | weak tests; a failed site run turns into exit 5 without its tail; UTF-8; report; match boundary; no tie to the template |
| 2 (head `464a7bf0`) | Codex | 1 / 1 / 0 | the new test class took ReleaseTest's skip; the exact matched string not shown in real output |
| 3 (head `4b149ac3`) | Codex | 0 / 0 / 0 | every fix verified |

Tokens and time: Codex 58,123 (145 s), 37,222 (117 s), 33,955 (59 s). Fresh-eyes: 117,978 tokens.

## Findings

| Id | Sev | Source | Finding | Status |
|---|---|---|---|---|
| R1-01 | BUG | Codex | a `placeholders.spec.ts` with a non-UTF-8 byte raises UnicodeDecodeError | fixed: read as bytes, decoded with surrogateescape; a test appends 0xff (exit 5, no crash) |
| R1-02 | RISK | Codex | no real run shows the filtered `npm test` prints the message on stdout | fixed by evidence: a real run on Playwright 1.65.1 (filled: on stdout, exit 1; unfilled: absent, exit 0) |
| F1-01 | RISK | fresh-eyes | tests pass with a `delisted()` that checks one line, or a confirmation that ignores the entry | fixed: two scenarios; both mutations now fail a test |
| F1-02 | RISK | fresh-eyes | a failed site run gives exit 5 with its tail dropped | fixed: confirmation runs only after a passing site run; otherwise NOT TRUSTED says why, with the tail. Exit stays 5: an unconfirmed edit to a protected file stays untrusted |
| F1-03 | NIT | fresh-eyes | same as R1-01 | fixed with R1-01 |
| F1-04 | NIT | fresh-eyes | an accepted removal beside another change is not named in the changed list | fixed |
| F1-05 | NIT | fresh-eyes | the match has no left boundary (`/de/privacy` would match `/privacy`) | fixed: matches `"Error: " + entry + FILLED_SAYS` |
| F1-06 | NIT | fresh-eyes | nothing ties the tool's copy of the message to the template | fixed: `TemplateContract` reads the shipped spec |
| R2-01 | BUG | Codex | adding `TemplateContract` moved `skipUnless(HAVE_TOOLS)` off `ReleaseTest` | fixed: decorator back; without npm on PATH, 63 run, 45 skipped |
| R2-02 | RISK | Codex | the exact `"Error: " + entry + FILLED_SAYS` not shown in real stdout | fixed by evidence: the tool's constant checked against the real stdout (filled: true, unfilled: false); the committed agy capture holds the same line |

Not acted on: Codex marked the fixture's provenance unverifiable (the agy transcript is not in the repo); its README says where it came from.

## What was run

- `make test-agy-release PYTHON=python3`: 63 tests OK on the final head. Without npm and node on PATH: OK, 45 skipped.
- The first four new tests against the tool as on `dbdedb36`: three fail ("5 != 0" for the trusted removal), that is,
  the old tool refused the removal agy made in the 0.39 run.
- `make check` on `e40dc787`: exit 0. Later fixes touch only the tool and its tests, which `make check` does not run.
- agy itself was never run.
