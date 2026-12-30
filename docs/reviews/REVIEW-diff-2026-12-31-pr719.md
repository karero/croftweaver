# DIFF review — PR #719 — four small owner fixes: page-link check, deploy check, team guide, ship-test line

Base `771cc663` · depth: Normal (a parser change in one skill's script, one test script, texts) · verdict: CLEAN · authority used: post, commit — this session created the PR, the worktree and the branch

| Round | Head | Artifact | Reviewers | Seconds, tokens | BUG/RISK/NIT |
|---|---|---|---|---|---|
| 1 | 71c47bbe | full, base 771cc663; evidence 5043 bytes | Codex alone (REVIEW-RULES): codex-cli 0.180.0, gpt-6.1-sol, config effort, read-only · fresh-eyes claude-sonnet-5-6, read-only by instruction | codex 160 s, 64,674 · fresh-eyes 141 s, 167,977 | 0/1/4 |
| 2 | 409cd183 | delta since 71c47bbe; evidence 5738 bytes | codex-cli 0.180.0, gpt-6.1-sol, medium, read-only | 65 s, 38,732 | 0/1/0 |
| 3 | 3bc43607 | delta since 409cd183; evidence 6342 bytes | codex-cli 0.180.0, gpt-6.1-sol, medium, read-only | 51 s, 23,363 | 0/0/0 |

| id | Sev | Source | Round | Finding | Status | Evidence |
|---|---|---|---|---|---|---|
| F1 | RISK | fresh-eyes | 1 | The new team-guide line installs `gh` but never says to sign in, so cloning a private repository would fail | fixed, externally_reverified | 409cd183; round 2 |
| F2 | NIT | fresh-eyes | 1 | `check_deploy.sh` comment read as if `deploy.sh` sets the caller's variable | fixed, externally_reverified | 409cd183; round 2 |
| F3 | NIT | fresh-eyes | 1 | BUGLOG: "run there with the variable" read as "in the README" | fixed, externally_reverified | 409cd183; round 2 |
| F4 | NIT | fresh-eyes | 1 | Release-notes row: a refresh changes the guide template, not a guide already written | fixed, externally_reverified | 409cd183; round 2 |
| F5 | NIT | fresh-eyes | 1 | README command needs `script` | fixed, externally_reverified | 409cd183; round 2 |
| G1 | RISK | codex | 2 | `gh auth login` alone may leave git without HTTPS credentials (SSH chosen), so the HTTPS clone fails | fixed, externally_reverified | 1c25f5cc and 3bc43607 (`gh auth setup-git`, per `gh auth setup-git --help`, gh 2.108.0); round 3. Not tried against a private repository |

Notes: rounds 2 and 3 were Codex alone. Round 1's UNVERIFIABLE on browser parsing of `dt`/`dd` was read in Chrome 156 (DOMParser, the test's six bodies: same results). The other entries (suite runs not reproduced by the reviewer) became no finding.

`make check` passed on 3bc43607 before the push.
