# DIFF review — PR #720 — two small maintainer fixes: the Antigravity release test's leftover processes, and the Keystatic test without .env

Base `771cc663` · depth: Normal (a maintainer's release tool and one test script; no user data, no production path) · verdict: CLEAN · authority used: post, commit — this session created the PR, the worktree and the branch

| Round | Head | Artifact | Reviewers | Seconds, tokens | BUG/RISK/NIT |
|---|---|---|---|---|---|
| 1 | 14efd15d | full, base 771cc663; evidence 2151 bytes | Codex alone (REVIEW-RULES): codex-cli 0.180.0, gpt-6.1-sol, config effort, read-only · fresh-eyes claude-sonnet-5-6, read-only by instruction | codex 171 s, 51,706 · fresh-eyes 177 s, 138,373 | 2/1/0 |
| 2 | 1d0b2797 | delta since 14efd15d; evidence 3007 bytes | codex-cli 0.180.0, gpt-6.1-sol, medium, read-only | 154 s, 39,404 | 2/0/0 |
| 3 | f33efa9d | delta since 1d0b2797; evidence 3532 bytes | codex-cli 0.180.0, gpt-6.1-sol, medium, read-only | 80 s, 31,247 | 0/0/0 |

| id | Sev | Source | Round | Finding | Status | Evidence |
|---|---|---|---|---|---|---|
| C1 | BUG | codex | 1 | A kill the system refused was passed over as "nothing left" | fixed, externally_reverified | 1d0b2797, completed by G1 and G2; round 3 |
| F1 | BUG | fresh-eyes | 1 | The new group kill emptied the report's line on killed processes | fixed, externally_reverified | 1d0b2797; rounds 2 and 3 |
| F2 | RISK | fresh-eyes | 1 | The BUGLOG row was closed although only agy's own process group is reached | fixed, externally_reverified | 1d0b2797 (the row says so; a new open row holds the check); round 2 |
| G1 | BUG | codex | 2 | A still-running leader was left out, so a refused kill after the timeout said nothing, and the wait had no bound | fixed, externally_reverified | f33efa9d; round 3 |
| G2 | BUG | codex | 2 | A `ps` that exits non-zero read as "nothing left" | fixed, externally_reverified | f33efa9d; round 3 |

Notes: rounds 2 and 3 were Codex alone. The new tests were checked by mutating the tool in a copy (five mutations, each caught). The 60-second bound on the final wait has no test; round 3 simulated a lasting refusal and saw `TimeoutExpired` come through. Not checked, and in an open BUGLOG row: whether agy starts its commands in its own process group (no run of agy was allowed). The test suite's Linux run is this PR's own CI.

`make check` passed on f33efa9d before the push.
