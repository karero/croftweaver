# DIFF review — PR 715 — starter comments that claimed too much, one privacy test case, bug-log closes

Base `8c7be33e` · depth: Normal (comments, one test case, one test message, log rows) · verdict: CLEAN · authority used: post, commit — this session created the PR, the worktree and the branch

| Round | Head | Artifact | Reviewers | Seconds, tokens | BUG/RISK/NIT |
|---|---|---|---|---|---|
| 1 | 473d106a | full, base 8c7be33e; evidence 11343 bytes | Codex alone (REVIEW-RULES): codex-cli 0.180.0, gpt-6.1-sol, config effort, read-only · fresh-eyes claude-sonnet-5-6, high, read-only by instruction | codex 118 s, 63,838 · fresh-eyes 179 s, 192,539 | 1/2/3 |
| 2 | 1e4d3e5c | delta since 473d106a; evidence 12281 bytes | codex-cli 0.180.0, gpt-6.1-sol, medium, read-only | 135 s, 58,227 | 0/1/0 |
| wording pass | 8c14caff | delta since 1e4d3e5c (one comment line) | codex-cli 0.180.0, gpt-6.1-sol, config effort, read-only | 39 s, 27,178 | 0/0/0 |

| id | Sev | Source | Round | Finding | Status | Evidence |
|---|---|---|---|---|---|---|
| G1 | BUG | fresh-eyes | 1 | The release-notes row left out a reworded test message and read as if an unused line had been added | fixed, externally_reverified | 1e4d3e5c; round 2 confirmed |
| G2 | RISK | fresh-eyes | 1 | This branch and PR 713 edit neighbouring rows of `docs/BUGLOG.md`: merged one after the other by union, five rows stay twice | follow-up: a merge step, no change to this diff | after the first of the two merges, merge main into the other, keep one of each row, run `scripts/check_buglog_rows.sh` |
| G3 | RISK | fresh-eyes | 1 | The dependabot comment dropped the `npm audit` pointer while its claim is not observed on GitHub | fixed, externally_reverified | 1e4d3e5c; round 2 confirmed |
| G4 | NIT | fresh-eyes | 1 | build-marker comment: the `<text>` case needs a space before `d` | fixed, externally_reverified | 1e4d3e5c; round 2 ran the function |
| G5 | NIT | fresh-eyes | 1 | privacy-host header did not cover the mark itself | fixed, externally_reverified | 1e4d3e5c |
| G6 | NIT | fresh-eyes | 1 | The closed `pointer/` row carried a warning about web addresses stopping an update | refuted | the release runbook refuses a release when the pointer differs from the last validated tree in more than the version; round 2 checked the README's version of the step |
| I1 | RISK | codex | 2 | "`npm audit` lists the flaw either way" promised what nothing showed | fixed, externally_reverified | 8c14caff; the wording pass confirmed |

Follow-ups: G2, at merge time.
Notes: UNVERIFIABLE entries asked: round 1 seven, round 2 two, wording pass one; none became a finding. Not observed on GitHub: a security pull request crossing a held major. No substantive BUG, so no wording pass was owed; it ran anyway as the prose-only re-gate for the last comment line.
