# DIFF review — PR 728 — say when a page meant for search is told to stay out of it
Base `4aa5a3aa0362912394fcc6680ca5319807068d9d` · depth: Normal (the starter test and the launch check ship to owners) · verdict: **PASS, no BUG or RISK open** · authority used: POST, WORKTREE-WRITE, BRANCH-COMMIT — atom A, this session created the PR, the worktree and the branch

| Round | Head | Artifact | Reviewers: version, model, effort, sandbox | seconds, tokens per seat | BUG/RISK/NIT (merged) |
|---|---|---|---|---|---|
| 1 | `486d5dad` | full diff without `docs/reviews/`, with evidence | codex-cli 0.180.0, gpt-6.1-sol, config effort, read-only · fresh-eyes claude-sonnet-5-6 subagent | 158 s, 55,961 · 387 s, 181,446 | 2/2/6 |
| 2 | `74fe07a2` | delta since `486d5dad`, with evidence and the round 1 record | codex, medium | 163 s, 53,463 | 3/1/0 |
| 3 | `e0f8f018` | delta since `74fe07a2`, with evidence and the round 2 record | codex, medium | 104 s, 31,172 | 0/0/0 |

| id | Sev | Source | Round | Finding — one line | Status | Evidence |
|---|---|---|---|---|---|---|
| R1-01 | BUG | codex | 1 | A UTF-16 page read as UTF-8 gave a false clean | fixed, externally reverified | an HTML body with a NUL byte is not judged; a test |
| R1-02 | BUG | codex | 1 | A sitemap entry with no address was skipped without a word | fixed, externally reverified | counted in a "not checked" line; a test |
| R1-03 | RISK | codex | 1 | How Google reads two header and tag forms was not established | see R2-04 | |
| R1-04 | RISK | fresh-eyes | 1 | An umlaut domain was never checked | replaced, see R2-01 | |
| R1-05 | NIT | fresh-eyes | 1 | Tests missed four behaviours | fixed, externally reverified | tests added |
| R1-06…08 | NIT | fresh-eyes | 1 | A list of pages hidden on purpose had no coverage line, kept hidden pages in the sitemap, and left the orphan test's comment wrong | fixed by cutting the list | the drift, llms and orphan tests would have asked an owner to list and link the hidden page |
| R1-09, R1-10 | NIT | fresh-eyes | 1 | No "run it again a minute after publishing"; `WHAT-THE-SKILLS-RUN.md` did not name the script | fixed, externally reverified | |
| R2-01 | BUG | codex | 2 | The umlaut conversion turned one domain with a sharp s into another | fixed by cutting the conversion, externally reverified | an address with letters outside a–z is refused before any request, asking for the `xn--` form |
| R2-02 | BUG | codex | 2 | The NUL guard threw away a header already found | fixed, externally reverified | a test with both on one response |
| R2-03 | BUG | codex | 2 | A new test made a real request | fixed, externally reverified | refused before any request |
| R2-04 | RISK | codex | 2 | As R1-03: a clean result could rest on the unestablished reading | fixed, externally reverified | a space-separated `noindex` is flagged; `noindex` after another crawler's name and a comma is "not checked" |

Merge link: `origin/main` `2d5fc860` merged in `8a08b529` without conflicts; `merge_link.sh` delta since `e0f8f018` reviewed by codex, 66 s, 31,741 tokens: no BUG, RISK or NIT.
Plan review (`PLAN-2026-12-31-noindex-check.md`): 3 rounds, stopped at 3, 23 findings, 365,635 tokens logged; round 3's fixes were not reviewed again as a plan.
Notes: what Google does with the two forms in R2-04 stays unverified; no pass rests on it. No real capture of an `X-Robots-Tag` header: the header cases are written from Google's page.
