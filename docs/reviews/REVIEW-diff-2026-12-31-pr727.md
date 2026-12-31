# DIFF review — PR 727 — link reports read every form of link; test scripts keep out of the caller's repository
Base `4aa5a3aa0362912394fcc6680ca5319807068d9d` (round 1: `8b5b46a4`, main merged in round 2) · depth: Normal (the scripts ship in the starter) · verdict: **PASS, no BUG or RISK open** · authority used: POST, WORKTREE-WRITE, BRANCH-COMMIT — atom A, this session created the PR, the worktree and the branch

| Round | Head | Artifact | Reviewers: version, model, effort, sandbox | seconds, tokens per seat | BUG/RISK/NIT (merged) |
|---|---|---|---|---|---|
| 1 | `22cc797e` | full diff from `8b5b46a4` without `docs/reviews/`, with evidence | codex-cli 0.180.0, gpt-6.1-sol, medium, read-only · fresh-eyes claude-sonnet-5-6 subagent | 213 s, 104,984 · 878 s, 245,492 | 3/3/2 |
| 2 | `26d76f00` | delta since `22cc797e` (merge link, `base:` 22cc797e), with evidence and the round 1 record | codex, as above | 219 s, 63,840 | 1/1/0 |
| 3 | `0a2c1984` | delta since `26d76f00` (`base:` 26d76f00), with evidence and the round 2 record | codex, as above | 78 s, 30,292 | 0/0/0 |

| id | Sev | Source | Round | Finding — one line | Status | Evidence |
|---|---|---|---|---|---|---|
| R1-01 | BUG | codex | 1 | The address cleaner kept control characters a browser strips, so such an outside link was left out | fixed, externally reverified | `f4af9eac`; invariant: both ends lose U+0000–U+0020, as `URL` does |
| R1-02 | BUG | fresh-eyes | 1 | A self-closed `<style/>` or `<script/>` in inline SVG made the parser swallow the links after it | fixed, externally reverified (round 3) | first by a regex (`f4af9eac`), replaced in `0a2c1984`: see R2-01 |
| R1-03 | BUG | fresh-eyes | 1 | More test files changed the caller's repository with `GIT_DIR` set, the starter's `tests/check_deploy.sh` among them | fixed, externally reverified (placement) | `f4af9eac`; decoy probe: antigravity release, analytics, three review tests and `check_deploy.sh` leave the decoy untouched |
| R1-04 | RISK | fresh-eyes | 1 | Without the parser the test skipped before looking for the skill's `--count` line | fixed, externally reverified | `f4af9eac` |
| R1-05 | RISK | fresh-eyes | 1 | The `GIT_DIR` case ran one script, its comment claimed more | fixed, externally reverified | `f4af9eac`, `26d76f00`; the new guard fails with one unset line removed |
| R1-06 | RISK | fresh-eyes | 1 | An older site may hold node-html-parser 8.x, which the release note assumes is enough | refuted | the link tests pass with 8.0.4 (the lowest the starter listed), 9.0.0 and 9.1.0 |
| R1-07, R1-08 | NIT | fresh-eyes | 1 | No test had a line break in an address; the no-node message named one file of two | fixed, externally reverified | `f4af9eac` |
| R2-01 | BUG | codex | 2 | The regex also removed `<script/>` from inside a quoted address | fixed, externally reverified | `0a2c1984`; nothing is removed from the page: the parser's swallowed text is read again. Variants: attribute holding `>` or `/>`, capitals, line breaks, a later `</style>`, a quoted address, a comment, CSS and script text holding a link |
| R2-02 | RISK | codex | 2 | `<style data-label=">"/>` got past the regex | fixed, externally reverified | `0a2c1984` |

Merge link: `origin/main` `2d5fc860` (the search-data fix, #726) merged in `e7929a51`; two conflicts resolved by keeping both sides (the workflow's path list and steps, `package.sh`'s file list). `merge_link.sh` delta since `0a2c1984` reviewed by codex, 79 s, 46,740 tokens: no BUG, RISK or NIT.

Follow-ups: `cloudflare-setup.test.mjs`, `plugin.test.mjs` and the npm installer's `install.test.mjs` fail when `GIT_DIR` is set, on main too; they write nothing to the caller.
Notes: UNVERIFIABLE asked: 9, 6 and 1 in rounds 1–3; confirmed as findings: 0.
Compared with a second parser (parse5) on 40,000 generated valid pages before round 1; the generator is not committed.
The link reports' new Windows CI step has not yet run.
`move-to-workers.test.mjs`, run with `GIT_DIR` naming a decoy repository after the rounds: 306 of 306 pass, the decoy untouched.
